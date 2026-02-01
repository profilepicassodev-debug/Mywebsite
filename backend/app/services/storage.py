"""
Supabase Storage utility functions for file uploads and management.
"""
import os
from datetime import datetime
from typing import Optional, Dict, Any
from fastapi import UploadFile, HTTPException, status
from app.services.supabase_client import get_client
from app.config import settings

BUCKET_NAME = os.getenv("SUPABASE_STORAGE_BUCKET", "uploads")


class StorageService:
    """Service for handling file uploads to Supabase Storage."""
    
    def __init__(self):
        self.bucket_name = BUCKET_NAME
    
    @property
    def bucket(self):
        """Get the storage bucket."""
        return get_client().storage.from_(self.bucket_name)
    
    async def upload_file(
        self, 
        file: UploadFile, 
        destination_path: str,
        content_type: Optional[str] = None,
        public: bool = True
    ) -> Dict[str, Any]:
        """
        Upload a file to Supabase Storage.
        
        Args:
            file: The file to upload
            destination_path: The path where the file should be stored in the bucket
            content_type: The MIME type of the file
            public: Whether the file should be publicly accessible
            
        Returns:
            Dict containing file metadata including the public URL
            
        Raises:
            HTTPException: If the upload fails
        """
        try:
            # Generate a unique filename to prevent collisions
            file_extension = os.path.splitext(file.filename or 'file')[1]
            unique_filename = f"{os.path.splitext(destination_path)[0]}_{int(datetime.utcnow().timestamp())}{file_extension}"
            
            # Read file contents
            contents = await file.read()
            
            # Upload to Supabase Storage
            result = self.bucket.upload(
                unique_filename,
                contents,
                file_options={
                    "content-type": content_type or file.content_type or "application/octet-stream"
                }
            )
            
            # Get public URL
            public_url = None
            if public:
                public_url = self.get_public_url(unique_filename)
            
            # Return file metadata
            return {
                "filename": file.filename,
                "content_type": content_type or file.content_type,
                "size": len(contents),
                "public_url": public_url,
                "storage_path": unique_filename,
                "bucket": self.bucket_name,
                "uploaded_at": datetime.utcnow().isoformat(),
                "metadata": {
                    "original_filename": file.filename,
                    "size_bytes": len(contents),
                    "content_type": content_type or file.content_type
                }
            }
            
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to upload file: {str(e)}"
            )
    
    def get_public_url(self, file_path: str) -> str:
        """Get the public URL for a file in the storage bucket."""
        return f"{settings.supabase_url}/storage/v1/object/public/{self.bucket_name}/{file_path}"
    
    def delete_file(self, file_path: str) -> bool:
        """
        Delete a file from the storage bucket.
        
        Returns:
            bool: True if the file was deleted, False if it didn't exist
        """
        try:
            self.bucket.remove([file_path])
            return True
        except Exception as e:
            if "not found" in str(e).lower():
                return False
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to delete file: {str(e)}"
            )
    
    def generate_signed_url(
        self, 
        file_path: str, 
        expiration: int = 3600
    ) -> str:
        """
        Generate a signed URL for a file in the storage bucket.
        
        Args:
            file_path: Path to the file in the bucket
            expiration: Expiration time in seconds (default: 1 hour)
            
        Returns:
            str: A signed URL for the file
        """
        try:
            result = self.bucket.create_signed_url(file_path, expiration)
            return result.get("signedURL", "")
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to generate signed URL: {str(e)}"
            )
    
    def list_files(self, path: str = "") -> list:
        """List files in a directory."""
        try:
            return self.bucket.list(path)
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to list files: {str(e)}"
            )


# Create a singleton instance
storage_service = StorageService()


# Standalone convenience functions for backward compatibility
async def upload_file(
    file: UploadFile,
    destination_path: str,
    content_type: Optional[str] = None,
    public: bool = True
) -> str:
    """
    Upload a file to Supabase Storage and return the public URL.
    
    Args:
        file: The file to upload
        destination_path: The path where the file should be stored
        content_type: The MIME type of the file
        public: Whether the file should be publicly accessible
        
    Returns:
        str: The public URL of the uploaded file
    """
    result = await storage_service.upload_file(file, destination_path, content_type, public)
    # Return public_url if available, otherwise generate it from storage_path
    if result.get("public_url"):
        return result["public_url"]
    elif result.get("storage_path"):
        return storage_service.get_public_url(result["storage_path"])
    else:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to get file URL after upload"
        )


def delete_file(file_path: str) -> bool:
    """
    Delete a file from Supabase Storage.
    
    Args:
        file_path: Path to the file in the bucket
        
    Returns:
        bool: True if the file was deleted, False if it didn't exist
    """
    return storage_service.delete_file(file_path)
