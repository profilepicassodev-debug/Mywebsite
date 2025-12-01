"""
Google Cloud Storage utility functions for file uploads and management.
"""
import os
from datetime import datetime
from typing import Optional, Tuple, Dict, Any
from fastapi import UploadFile, HTTPException, status
from google.cloud import storage

# Initialize the GCS client
client = storage.Client()
BUCKET_NAME = os.getenv("GOOGLE_STORAGE_BUCKET", "thexlgym-63422.appspot.com")

class StorageService:
    """Service for handling file uploads to Google Cloud Storage."""
    
    def __init__(self):
        self.bucket = client.bucket(BUCKET_NAME)
    
    async def upload_file(
        self, 
        file: UploadFile, 
        destination_path: str,
        content_type: Optional[str] = None,
        public: bool = True
    ) -> Dict[str, Any]:
        """
        Upload a file to Google Cloud Storage.
        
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
            
            # Create a new blob and upload the file
            blob = self.bucket.blob(unique_filename)
            
            # Set content type if provided
            if content_type:
                blob.content_type = content_type
            
            # Upload the file
            contents = await file.read()
            blob.upload_from_string(
                contents,
                content_type=content_type or file.content_type
            )
            
            # Make the file publicly accessible if needed
            if public:
                blob.make_public()
            
            # Return file metadata
            return {
                "filename": file.filename,
                "content_type": content_type or file.content_type,
                "size": len(contents),
                "public_url": blob.public_url if public else None,
                "storage_path": unique_filename,
                "bucket": BUCKET_NAME,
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
        blob = self.bucket.blob(file_path)
        return blob.public_url
    
    def delete_file(self, file_path: str) -> bool:
        """
        Delete a file from the storage bucket.
        
        Returns:
            bool: True if the file was deleted, False if it didn't exist
        """
        blob = self.bucket.blob(file_path)
        try:
            blob.delete()
            return True
        except Exception as e:
            if e.code == 404:
                return False
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to delete file: {str(e)}"
            )
    
    def generate_signed_url(
        self, 
        file_path: str, 
        expiration: int = 3600,
        method: str = 'GET'
    ) -> str:
        """
        Generate a signed URL for a file in the storage bucket.
        
        Args:
            file_path: Path to the file in the bucket
            expiration: Expiration time in seconds (default: 1 hour)
            method: HTTP method allowed (default: GET)
            
        Returns:
            str: A signed URL for the file
        """
        try:
            blob = self.bucket.blob(file_path)
            url = blob.generate_signed_url(
                expiration=expiration,
                method=method.upper(),
                version='v4'
            )
            return url
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Failed to generate signed URL: {str(e)}"
            )

# Create a singleton instance
storage_service = StorageService()
