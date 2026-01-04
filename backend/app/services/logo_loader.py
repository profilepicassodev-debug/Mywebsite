"""
Helper module to load logo for email templates
"""
import os
import base64
from pathlib import Path

def get_logo_base64() -> str:
    """
    Load logo as base64 encoded string for email embedding.
    Returns empty string if logo file not found.
    """
    try:
        # Get the backend directory (where this file is located)
        # __file__ is app/services/logo_loader.py
        # So parent.parent.parent is the project root
        current_file = Path(__file__).resolve()  # Get absolute path
        backend_dir = current_file.parent.parent  # app/services -> app -> backend
        project_root = backend_dir.parent  # backend -> project root
        
        logo_paths = [
            project_root / "admin-panel" / "public" / "TheXlGymlogo.png",
            project_root / "public" / "TheXlGymlogo.png",
            # Try relative to current working directory
            Path("admin-panel/public/TheXlGymlogo.png"),
            Path("../admin-panel/public/TheXlGymlogo.png"),
            # Try absolute paths if we're in a deployed environment
            Path("/app/admin-panel/public/TheXlGymlogo.png"),
            Path("/var/www/admin-panel/public/TheXlGymlogo.png"),
        ]
        
        import logging
        logger = logging.getLogger(__name__)
        logger.debug(f"Looking for logo. Project root: {project_root}, Backend dir: {backend_dir}")
        
        for logo_path in logo_paths:
            try:
                # Resolve to absolute path
                abs_path = logo_path.resolve() if logo_path.is_absolute() else (project_root / logo_path).resolve()
                logger.debug(f"Checking logo path: {abs_path}")
                
                if abs_path.exists() and abs_path.is_file():
                    with open(abs_path, "rb") as f:
                        logo_data = f.read()
                        if len(logo_data) > 0:
                            base64_data = base64.b64encode(logo_data).decode()
                            logger.info(f"Logo loaded successfully from: {abs_path}")
                            return f"data:image/png;base64,{base64_data}"
            except (OSError, IOError, ValueError) as e:
                # Continue to next path if this one fails
                logger.debug(f"Failed to load logo from {logo_path}: {str(e)}")
                continue
        
        # If logo not found, return empty string (will use URL fallback)
        logger.warning("Logo file not found in any of the expected locations")
        return ""
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.warning(f"Error loading logo: {str(e)}", exc_info=True)
        return ""

