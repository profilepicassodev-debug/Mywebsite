/**
 * Image compression utility
 * Compresses images to a maximum size while maintaining aspect ratio
 */

export interface CompressionOptions {
  maxWidth?: number;
  maxHeight?: number;
  quality?: number; // 0.1 to 1.0
  maxSizeKB?: number; // Maximum file size in KB
}

const DEFAULT_OPTIONS: Required<CompressionOptions> = {
  maxWidth: 800,
  maxHeight: 800,
  quality: 0.8,
  maxSizeKB: 200, // 200KB max
};

/**
 * Compress an image file
 * @param file - The image file to compress
 * @param options - Compression options
 * @returns Promise<File> - Compressed image file
 */
export async function compressImage(
  file: File,
  options: CompressionOptions = {}
): Promise<File> {
  const opts = { ...DEFAULT_OPTIONS, ...options };

  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    
    reader.onload = (e) => {
      const img = new Image();
      
      img.onload = () => {
        // Calculate new dimensions maintaining aspect ratio
        let width = img.width;
        let height = img.height;
        
        if (width > opts.maxWidth || height > opts.maxHeight) {
          const aspectRatio = width / height;
          
          if (width > height) {
            width = Math.min(width, opts.maxWidth);
            height = width / aspectRatio;
          } else {
            height = Math.min(height, opts.maxHeight);
            width = height * aspectRatio;
          }
        }
        
        // Create canvas and draw resized image
        const canvas = document.createElement('canvas');
        canvas.width = width;
        canvas.height = height;
        const ctx = canvas.getContext('2d');
        
        if (!ctx) {
          reject(new Error('Failed to get canvas context'));
          return;
        }
        
        ctx.drawImage(img, 0, 0, width, height);
        
        // Convert to blob with quality
        canvas.toBlob(
          (blob) => {
            if (!blob) {
              reject(new Error('Failed to compress image'));
              return;
            }
            
            // Check if file size is acceptable
            const sizeKB = blob.size / 1024;
            
            // If still too large, reduce quality further
            if (sizeKB > opts.maxSizeKB) {
              const reducedQuality = Math.max(0.1, opts.quality * (opts.maxSizeKB / sizeKB));
              canvas.toBlob(
                (finalBlob) => {
                  if (!finalBlob) {
                    reject(new Error('Failed to compress image'));
                    return;
                  }
                  
                  const compressedFile = new File(
                    [finalBlob],
                    file.name,
                    { type: file.type || 'image/jpeg' }
                  );
                  resolve(compressedFile);
                },
                file.type || 'image/jpeg',
                reducedQuality
              );
            } else {
              const compressedFile = new File(
                [blob],
                file.name,
                { type: file.type || 'image/jpeg' }
              );
              resolve(compressedFile);
            }
          },
          file.type || 'image/jpeg',
          opts.quality
        );
      };
      
      img.onerror = () => {
        reject(new Error('Failed to load image'));
      };
      
      img.src = e.target?.result as string;
    };
    
    reader.onerror = () => {
      reject(new Error('Failed to read file'));
    };
    
    reader.readAsDataURL(file);
  });
}

/**
 * Compress image for profile picture (smaller size)
 * Optimized for form display: 112px x 128px (w-28 h-32)
 */
export async function compressProfilePicture(file: File): Promise<File> {
  return compressImage(file, {
    maxWidth: 400,
    maxHeight: 400,
    quality: 0.7,
    maxSizeKB: 100, // 100KB for profile pictures
  });
}

/**
 * Compress image to exact display size (for preview)
 * This ensures the preview matches the form field size
 */
export async function compressToDisplaySize(file: File, width: number = 112, height: number = 128): Promise<File> {
  return compressImage(file, {
    maxWidth: width * 2, // 2x for retina displays
    maxHeight: height * 2,
    quality: 0.8,
    maxSizeKB: 50, // Even smaller for preview
  });
}

