"""
Vercel serverless function entry point
"""
from app.main import app

# Export the app for Vercel
# Vercel looks for 'app' or 'application' variable
application = app


