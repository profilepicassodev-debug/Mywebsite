"""
Firebase Cloud Functions for TheXL Gym Backend
This wraps the FastAPI backend to run on Cloud Functions using Functions Framework
"""
import os
import sys
from functions_framework import create_app

# Add the backend directory to the path
backend_path = os.path.join(os.path.dirname(__file__), '..', 'backend')
if backend_path not in sys.path:
    sys.path.insert(0, backend_path)

# Import after path is set
from app.main import create_app as create_fastapi_app

# Initialize the FastAPI app
fastapi_app = create_fastapi_app()

# Create Cloud Functions app wrapper
app = create_app(fastapi_app)

# Cloud Functions entry point
def api(request):
    """
    Cloud Functions HTTP entry point
    This function is called by Cloud Functions for each HTTP request
    """
    return app(request.environ, lambda status, headers: None)
