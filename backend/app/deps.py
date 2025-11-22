from fastapi import Depends, HTTPException, Header
from typing import Optional
from app.jwt_utils import verify_access_token


async def get_current_user(authorization: Optional[str] = Header(None)):
    """
    Verify JWT access token and return user information.
    """
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="Missing bearer token")
    
    token = authorization.split(" ", 1)[1]
    decoded = verify_access_token(token)
    
    if not decoded:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    
    # Return user info in a consistent format
    return {
        "userId": decoded.get("userId"),
        "email": decoded.get("email"),
        "role": decoded.get("role"),
        "permissions": decoded.get("permissions", []),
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

