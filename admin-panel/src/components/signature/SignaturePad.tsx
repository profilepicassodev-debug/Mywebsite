'use client';

import { useRef, useState, useEffect } from 'react';
import { Upload, X } from 'lucide-react';

interface SignaturePadProps {
  width?: number;
  height?: number;
  backgroundColor?: string;
  penColor?: string;
  strokeWidth?: number;
  onSignatureChange?: (signatureDataUrl: string | null) => void;
  initialSignature?: string | null;
  label?: string;
  required?: boolean;
}

export default function SignaturePad({
  width,
  height = 150,
  backgroundColor = '#ffffff',
  penColor = '#000000',
  strokeWidth = 3,
  onSignatureChange,
  initialSignature = null,
  label,
  required = false,
}: SignaturePadProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const containerRef = useRef<HTMLDivElement>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [isDrawing, setIsDrawing] = useState(false);
  const [hasSignature, setHasSignature] = useState(false);
  const [canvasSize, setCanvasSize] = useState({ width: width || 400, height });
  const [isUploading, setIsUploading] = useState(false);

  // Responsive width - full width on mobile, fixed on desktop
  useEffect(() => {
    const updateSize = () => {
      if (containerRef.current && !width) {
        const containerWidth = containerRef.current.offsetWidth;
        setCanvasSize({ width: Math.min(containerWidth, 500), height });
      } else if (width) {
        setCanvasSize({ width, height });
      }
    };

    updateSize();
    window.addEventListener('resize', updateSize);
    return () => window.removeEventListener('resize', updateSize);
  }, [width, height]);


  const getCoordinates = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    const canvas = canvasRef.current;
    if (!canvas) return null;

    const rect = canvas.getBoundingClientRect();
    const scaleX = canvas.width / rect.width;
    const scaleY = canvas.height / rect.height;

    if ('touches' in e && e.touches.length > 0) {
      // Touch event
      return {
        x: (e.touches[0].clientX - rect.left) * scaleX,
        y: (e.touches[0].clientY - rect.top) * scaleY,
      };
    } else if ('clientX' in e) {
      // Mouse event
      return {
        x: (e.clientX - rect.left) * scaleX,
        y: (e.clientY - rect.top) * scaleY,
      };
    }
    return null;
  };

  const startDrawing = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    e.preventDefault(); // Prevent scrolling on touch devices
    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const coords = getCoordinates(e);
    if (!coords) return;

    setIsDrawing(true);
    ctx.beginPath();
    ctx.moveTo(coords.x, coords.y);
  };

  const draw = (e: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    e.preventDefault(); // Prevent scrolling on touch devices
    if (!isDrawing) return;

    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    const coords = getCoordinates(e);
    if (!coords) return;

    ctx.lineTo(coords.x, coords.y);
    ctx.stroke();
    setHasSignature(true);
    saveSignature();
  };

  const stopDrawing = (e?: React.MouseEvent<HTMLCanvasElement> | React.TouchEvent<HTMLCanvasElement>) => {
    if (e) e.preventDefault();
    setIsDrawing(false);
    saveSignature();
  };

  const saveSignature = () => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const dataUrl = canvas.toDataURL('image/png');
    onSignatureChange?.(dataUrl);
  };

  const clearSignature = () => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    ctx.clearRect(0, 0, canvas.width, canvas.height);
    // Redraw background
    ctx.fillStyle = backgroundColor;
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    setHasSignature(false);
    onSignatureChange?.(null);
    
    // Clear file input
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  const handleImageUpload = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    // Validate file type
    if (!file.type.startsWith('image/')) {
      alert('Please select an image file (JPG, PNG, etc.)');
      return;
    }

    // Validate file size (max 5MB)
    if (file.size > 5 * 1024 * 1024) {
      alert('Image size should be less than 5MB');
      return;
    }

    setIsUploading(true);
    const reader = new FileReader();
    
    reader.onloadend = () => {
      const img = new Image();
      img.onload = () => {
        const canvas = canvasRef.current;
        if (!canvas) {
          setIsUploading(false);
          return;
        }

        const ctx = canvas.getContext('2d');
        if (!ctx) {
          setIsUploading(false);
          return;
        }

        // Clear canvas
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        
        // Fill background
        ctx.fillStyle = backgroundColor;
        ctx.fillRect(0, 0, canvas.width, canvas.height);

        // Calculate dimensions to fit image while maintaining aspect ratio
        const imgAspect = img.width / img.height;
        const canvasAspect = canvas.width / canvas.height;
        
        let drawWidth = canvas.width;
        let drawHeight = canvas.height;
        let offsetX = 0;
        let offsetY = 0;

        if (imgAspect > canvasAspect) {
          // Image is wider - fit to width
          drawHeight = canvas.width / imgAspect;
          offsetY = (canvas.height - drawHeight) / 2;
        } else {
          // Image is taller - fit to height
          drawWidth = canvas.height * imgAspect;
          offsetX = (canvas.width - drawWidth) / 2;
        }

        // Draw image centered on canvas
        ctx.drawImage(img, offsetX, offsetY, drawWidth, drawHeight);
        
        // Convert to data URL and save
        const dataUrl = canvas.toDataURL('image/png');
        setHasSignature(true);
        onSignatureChange?.(dataUrl);
        setIsUploading(false);
      };
      
      img.onerror = () => {
        alert('Failed to load image. Please try another file.');
        setIsUploading(false);
      };
      
      img.src = reader.result as string;
    };
    
    reader.onerror = () => {
      alert('Failed to read file. Please try again.');
      setIsUploading(false);
    };
    
    reader.readAsDataURL(file);
  };

  // Initialize canvas and load initial signature
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    // Set canvas size (actual pixel size)
    canvas.width = canvasSize.width;
    canvas.height = canvasSize.height;

    // Set CSS size (display size)
    canvas.style.width = `${canvasSize.width}px`;
    canvas.style.height = `${canvasSize.height}px`;

    // Set drawing style
    ctx.strokeStyle = penColor;
    ctx.lineWidth = strokeWidth;
    ctx.lineCap = 'round';
    ctx.lineJoin = 'round';

    // Fill background
    ctx.fillStyle = backgroundColor;
    ctx.fillRect(0, 0, canvasSize.width, canvasSize.height);

    // Load initial signature after canvas is ready
    if (initialSignature) {
      const img = new Image();
      img.crossOrigin = 'anonymous';
      img.onload = () => {
        // Clear canvas first
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        
        // Fill background
        ctx.fillStyle = backgroundColor;
        ctx.fillRect(0, 0, canvas.width, canvas.height);
        
        // Calculate dimensions to fit image while maintaining aspect ratio
        const imgAspect = img.width / img.height;
        const canvasAspect = canvas.width / canvas.height;
        
        let drawWidth = canvas.width;
        let drawHeight = canvas.height;
        let offsetX = 0;
        let offsetY = 0;

        if (imgAspect > canvasAspect) {
          // Image is wider - fit to width
          drawHeight = canvas.width / imgAspect;
          offsetY = (canvas.height - drawHeight) / 2;
        } else {
          // Image is taller - fit to height
          drawWidth = canvas.height * imgAspect;
          offsetX = (canvas.width - drawWidth) / 2;
        }

        // Draw image centered on canvas
        ctx.drawImage(img, offsetX, offsetY, drawWidth, drawHeight);
        setHasSignature(true);
      };
      img.onerror = () => {
        console.error('Failed to load signature image:', initialSignature);
        setHasSignature(false);
      };
      img.src = initialSignature;
    } else {
      setHasSignature(false);
    }
  }, [canvasSize, backgroundColor, penColor, strokeWidth, initialSignature]);

  return (
    <div className="w-full">
      {label && (
        <label className="block text-sm font-bold text-gray-900 mb-2">
          {label} {required && <span className="text-red-500">*</span>}
        </label>
      )}
      <div 
        ref={containerRef}
        className="relative w-full bg-gray-50 rounded-lg border-2 border-gray-300 p-2"
        style={{ minHeight: `${canvasSize.height + 20}px` }}
      >
        <div className="flex items-center justify-between mb-2 px-1">
          <div className="text-xs text-gray-500">
            {typeof window !== 'undefined' && 'ontouchstart' in window 
              ? '👆 Use your finger to sign' 
              : '🖱️ Use mouse or touchscreen to sign'}
          </div>
          <div className="flex items-center gap-2">
            <input
              ref={fileInputRef}
              type="file"
              accept="image/*"
              onChange={handleImageUpload}
              className="hidden"
              id={`signature-upload-${label?.replace(/\s+/g, '-').toLowerCase() || 'default'}`}
            />
            <label
              htmlFor={`signature-upload-${label?.replace(/\s+/g, '-').toLowerCase() || 'default'}`}
              className="flex items-center gap-1 px-2 py-1 text-xs font-medium text-blue-600 bg-blue-50 hover:bg-blue-100 rounded-lg cursor-pointer transition-colors border border-blue-200"
              title="Upload signature image"
            >
              <Upload className="w-3 h-3" />
              <span>Upload</span>
            </label>
          </div>
        </div>
        <canvas
          ref={canvasRef}
          onMouseDown={startDrawing}
          onMouseMove={draw}
          onMouseUp={stopDrawing}
          onMouseLeave={stopDrawing}
          onTouchStart={startDrawing}
          onTouchMove={draw}
          onTouchEnd={stopDrawing}
          onTouchCancel={stopDrawing}
          className="border border-gray-200 rounded-lg cursor-crosshair touch-none"
          style={{ 
            width: '100%', 
            maxWidth: `${canvasSize.width}px`,
            height: `${canvasSize.height}px`,
            display: 'block',
            margin: '0 auto'
          }}
        />
        {isUploading && (
          <div className="absolute inset-0 flex items-center justify-center bg-white/80 rounded-lg z-10">
            <div className="text-center">
              <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600 mx-auto mb-2"></div>
              <p className="text-sm text-gray-600">Loading image...</p>
            </div>
          </div>
        )}
        {!hasSignature && !isUploading && (
          <div className="absolute inset-0 flex items-center justify-center pointer-events-none pt-8">
            <p className="text-gray-400 text-sm">Sign here or upload image</p>
          </div>
        )}
        {hasSignature && !isUploading && (
          <button
            type="button"
            onClick={clearSignature}
            className="absolute top-3 right-3 p-2 rounded-lg bg-red-100 hover:bg-red-200 transition-colors shadow-sm z-10"
            title="Clear signature"
          >
            <X className="w-4 h-4 text-red-600" />
          </button>
        )}
      </div>
      {!hasSignature && required && (
        <p className="text-xs text-red-500 mt-1">Signature is required</p>
      )}
    </div>
  );
}
