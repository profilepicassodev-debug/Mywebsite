from fastapi import Depends, HTTPException, Header
from typing import Optional
from app.jwt_utils import verify_access_token
from app.services.supabase import get_doc


async def get_current_user(authorization: Optional[str] = Header(None)):
    """
    Verify JWT access token and return user information with location context.
    """
    import logging
    logger = logging.getLogger(__name__)
    
    if not authorization or not authorization.lower().startswith("bearer "):
        logger.warning("Missing or invalid authorization header")
        raise HTTPException(status_code=401, detail="Missing bearer token")
    
    token = authorization.split(" ", 1)[1]
    
    if not token:
        logger.warning("Empty token in authorization header")
        raise HTTPException(status_code=401, detail="Invalid token")
    
    decoded = verify_access_token(token)
    
    if not decoded:
        logger.warning(f"Token verification failed. Token length: {len(token)}, Token preview: {token[:20]}...")
        # More helpful error message
        raise HTTPException(
            status_code=401, 
            detail="Invalid or expired token. Please log out and log back in to get fresh tokens."
        )
    
    # Get user from database to fetch location_id
    user_id = decoded.get("userId")
    user_doc = get_doc("users", user_id) if user_id else None
    
    # Extract location_id from token or user document
    location_id = decoded.get("location_id") or (user_doc.get("location_id") if user_doc else None)
    
    # Return user info in a consistent format
    return {
        "userId": decoded.get("userId"),
        "email": decoded.get("email"),
        "role": decoded.get("role"),
        "permissions": decoded.get("permissions", []),
        "location_id": location_id,
        "id": decoded.get("userId")  # For backward compatibility
    }


def require_roles(*allowed_roles: str):
    """
    Dependency to check if user has required role.
    """
    async def checker(user: dict = Depends(get_current_user)):
        role = user.get("role")
        if allowed_roles and role not in allowed_roles:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        return user

    return checker


def get_location_filter(user: dict):
    """
    Helper function to get location filter for queries.
    Returns None for superadmin/accountant (no filter), or location_id filter for others.
    """
    user_role = (user.get("role") or "").lower()
    location_id = user.get("location_id")
    
    # Superadmin and accountant can see all locations
    if user_role in ("superadmin", "super_admin", "accountant"):
        return None
    
    # Other users are filtered by their location
    return location_id

