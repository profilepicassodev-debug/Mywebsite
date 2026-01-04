"""
JWT utility functions for token generation and verification.
Compatible with the frontend JWT implementation.
"""
import os
import logging
from datetime import datetime, timedelta
from typing import Optional, Dict, Any
import jwt
from jwt import PyJWTError

logger = logging.getLogger(__name__)

# JWT secrets - should match frontend or use environment variables
JWT_SECRET = os.getenv("JWT_SECRET", "your-super-secret-jwt-key-change-this-in-production")
JWT_REFRESH_SECRET = os.getenv("JWT_REFRESH_SECRET", "your-super-secret-refresh-key-change-this-in-production")

# Log JWT secret status (without exposing the actual secret)
if not JWT_SECRET or JWT_SECRET == "your-super-secret-jwt-key-change-this-in-production":
    logger.warning("⚠️ JWT_SECRET is using default value. This may cause authentication issues in production!")
    logger.warning("⚠️ Set JWT_SECRET environment variable on your deployment platform (e.g., Vercel)")

# Token expiration times
ACCESS_TOKEN_EXPIRY = timedelta(minutes=15)  # 15 minutes
REFRESH_TOKEN_EXPIRY = timedelta(days=7)  # 7 days


def generate_access_token(payload: Dict[str, Any]) -> str:
    """
    Generate an access token (short-lived, 15 minutes).
    
    Args:
        payload: Dictionary containing userId, email, role, permissions
        
    Returns:
        Encoded JWT access token
    """
    now = datetime.utcnow()
    token_payload = {
        **payload,
        "iat": now,
        "exp": now + ACCESS_TOKEN_EXPIRY,
        "iss": "thexl-gym-admin",
        "aud": "thexl-gym-users"
    }
    return jwt.encode(token_payload, JWT_SECRET, algorithm="HS256")


def generate_refresh_token(payload: Dict[str, Any]) -> str:
    """
    Generate a refresh token (long-lived, 7 days).
    
    Args:
        payload: Dictionary containing userId and email
        
    Returns:
        Encoded JWT refresh token
    """
    now = datetime.utcnow()
    token_payload = {
        "userId": payload.get("userId"),
        "email": payload.get("email"),
        "iat": now,
        "exp": now + REFRESH_TOKEN_EXPIRY,
        "iss": "thexl-gym-admin",
        "aud": "thexl-gym-users"
    }
    return jwt.encode(token_payload, JWT_REFRESH_SECRET, algorithm="HS256")


def generate_token_pair(payload: Dict[str, Any]) -> Dict[str, str]:
    """
    Generate both access and refresh tokens.
    
    Args:
        payload: Dictionary containing userId, email, role, permissions
        
    Returns:
        Dictionary with accessToken and refreshToken
    """
    access_token = generate_access_token(payload)
    refresh_token = generate_refresh_token(payload)
    return {
        "accessToken": access_token,
        "refreshToken": refresh_token
    }


def verify_access_token(token: str) -> Optional[Dict[str, Any]]:
    """
    Verify an access token.
    
    Args:
        token: JWT access token string
        
    Returns:
        Decoded token payload if valid, None otherwise
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        payload = jwt.decode(
            token,
            JWT_SECRET,
            algorithms=["HS256"],
            issuer="thexl-gym-admin",
            audience="thexl-gym-users"
        )
        return payload
    except jwt.ExpiredSignatureError:
        logger.warning("Token expired")
        return None
    except jwt.InvalidIssuerError:
        logger.warning(f"Invalid issuer in token. Expected: thexl-gym-admin, JWT_SECRET set: {bool(JWT_SECRET)}")
        return None
    except jwt.InvalidAudienceError:
        logger.warning("Invalid audience in token. Expected: thexl-gym-users")
        return None
    except jwt.InvalidSignatureError:
        logger.warning(f"Invalid token signature. JWT_SECRET set: {bool(JWT_SECRET)}, JWT_SECRET length: {len(JWT_SECRET) if JWT_SECRET else 0}")
        return None
    except PyJWTError as e:
        logger.warning(f"JWT verification error: {str(e)}")
        return None
    except Exception as e:
        logger.error(f"Unexpected error verifying token: {str(e)}", exc_info=True)
        return None


def verify_refresh_token(token: str) -> Optional[Dict[str, Any]]:
    """
    Verify a refresh token.
    
    Args:
        token: JWT refresh token string
        
    Returns:
        Decoded token payload with userId and email if valid, None otherwise
    """
    try:
        payload = jwt.decode(
            token,
            JWT_REFRESH_SECRET,
            algorithms=["HS256"],
            issuer="thexl-gym-admin",
            audience="thexl-gym-users"
        )
        return payload
    except jwt.ExpiredSignatureError:
        logger.warning("Refresh token expired")
        return None
    except jwt.InvalidIssuerError:
        logger.warning(f"Invalid issuer in refresh token. Expected: thexl-gym-admin")
        return None
    except jwt.InvalidAudienceError:
        logger.warning("Invalid audience in refresh token. Expected: thexl-gym-users")
        return None
    except jwt.InvalidSignatureError:
        logger.warning(f"Invalid refresh token signature. JWT_REFRESH_SECRET set: {bool(JWT_REFRESH_SECRET)}")
        return None
    except PyJWTError as e:
        logger.warning(f"Refresh token verification error: {str(e)}")
        return None
    except Exception as e:
        logger.error(f"Unexpected error verifying refresh token: {str(e)}", exc_info=True)
        return None
