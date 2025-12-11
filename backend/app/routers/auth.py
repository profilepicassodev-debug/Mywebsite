"""
Authentication router for JWT-based login, refresh, and MPIN management.
"""
from fastapi import APIRouter, Depends, HTTPException, Header
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, EmailStr
from typing import Optional
import bcrypt
from datetime import datetime

from app.deps import get_current_user
from app.jwt_utils import generate_token_pair, verify_refresh_token, verify_access_token
from app.services.supabase import get_doc, create_doc, update_doc, list_docs

router = APIRouter(prefix="/auth", tags=["auth"])
security = HTTPBearer()


class LoginRequest(BaseModel):
    email: EmailStr
    password: str
    device_name: Optional[str] = None


class LoginResponse(BaseModel):
    access_token: str
    refresh_token: str
    expires_in: int
    user: dict
    requires_mpin_setup: bool = False


class RefreshTokenRequest(BaseModel):
    refresh_token: str


class RefreshTokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    expires_in: int


class MPINSetupRequest(BaseModel):
    mpin: str  # 4-6 digit PIN


class MPINVerifyRequest(BaseModel):
    mpin: str


class MPINChangeRequest(BaseModel):
    old_mpin: str
    new_mpin: str


@router.post("/login", response_model=LoginResponse)
async def login(login_data: LoginRequest):
    """
    Login with email and password. Returns JWT tokens.
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        logger.info(f"Login attempt for email: {login_data.email}")
        
        # Find user by email in Supabase (case-insensitive search)
        try:
            # Use case-insensitive search with ilike
            users = list_docs("users", limit=1000, where=[("email", "ilike", login_data.email)])
            
            # If no match with ilike, try exact match as fallback
            if not users:
                users = list_docs("users", limit=1000, where=[("email", "==", login_data.email)])
            
            logger.info(f"Found {len(users)} user(s) with email: {login_data.email}")
        except RuntimeError as runtime_error:
            # Supabase client initialization error
            logger.error(f"Supabase client error: {str(runtime_error)}", exc_info=True)
            raise HTTPException(status_code=500, detail="Database connection error. Please try again.")
        except Exception as db_error:
            logger.error(f"Database error during user lookup: {str(db_error)}", exc_info=True)
            # For other database errors, return generic message to avoid exposing internals
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        if not users:
            logger.warning(f"No user found with email: {login_data.email}")
            # Log available emails for debugging (first 5 only, truncated)
            try:
                sample_users = list_docs("users", limit=5)
                sample_emails = [u.get("email", "N/A")[:30] for u in sample_users]
                logger.info(f"Sample emails in database (first 5): {sample_emails}")
            except Exception as e:
                logger.error(f"Could not fetch sample users: {str(e)}")
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        user = users[0]
        logger.info(f"User found: id={user.get('id')}, role={user.get('role')}, email={user.get('email')}")
        
        # Verify password
        stored_password_hash = user.get("password")
        if not stored_password_hash:
            logger.warning(f"User {login_data.email} (id: {user.get('id')}) has no password set")
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        # Check if password is hashed (starts with $2b$ for bcrypt)
        if stored_password_hash.startswith("$2b$"):
            try:
                is_valid = bcrypt.checkpw(
                    login_data.password.encode('utf-8'),
                    stored_password_hash.encode('utf-8')
                )
                logger.info(f"Password verification (bcrypt): {is_valid}")
            except Exception as bcrypt_error:
                logger.error(f"Bcrypt verification error: {str(bcrypt_error)}")
                is_valid = False
        else:
            # Legacy plain text password (for migration)
            is_valid = stored_password_hash == login_data.password
            logger.info(f"Password verification (plain text): {is_valid}")
        
        if not is_valid:
            logger.warning(f"Invalid password for user: {login_data.email}")
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        # Check if MPIN is set up
        mpin_hash = user.get("mpin_hash")
        requires_mpin_setup = mpin_hash is None
        
        # Get location_id from user document
        location_id = user.get("location_id")
        
        # Generate JWT tokens
        token_payload = {
            "userId": user.get("id") or user.get("uid"),
            "email": user.get("email"),
            "role": user.get("role", "member"),
            "permissions": user.get("permissions", []),
            "location_id": location_id  # Include location_id in token
        }
        
        tokens = generate_token_pair(token_payload)
        
        # Update last login
        update_data = {
            "last_login": datetime.utcnow().isoformat(),
            "device_name": login_data.device_name
        }
        update_doc("users", user.get("id") or user.get("uid"), update_data)
        
        # Prepare user response (exclude sensitive data)
        user_response = {
            "id": user.get("id") or user.get("uid"),
            "email": user.get("email"),
            "name": user.get("name"),
            "role": user.get("role", "member"),
            "permissions": user.get("permissions", []),
            "location_id": location_id
        }
        
        return LoginResponse(
            access_token=tokens["accessToken"],
            refresh_token=tokens["refreshToken"],
            expires_in=900,  # 15 minutes in seconds
            user=user_response,
            requires_mpin_setup=requires_mpin_setup
        )
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Login failed: {str(e)}")


@router.post("/refresh", response_model=RefreshTokenResponse)
@router.post("/refresh-token", response_model=RefreshTokenResponse)  # Alias for mobile compatibility
async def refresh_token(refresh_data: RefreshTokenRequest):
    """
    Refresh access token using refresh token.
    """
    try:
        # Verify refresh token
        payload = verify_refresh_token(refresh_data.refresh_token)
        if not payload:
            raise HTTPException(status_code=401, detail="Invalid refresh token")
        
        # Get user from database
        user_id = payload.get("userId")
        users = list_docs("users", limit=1, where=[("id", "==", user_id)])
        
        if not users:
            raise HTTPException(status_code=401, detail="User not found")
        
        user = users[0]
        
        # Get location_id from user document
        location_id = user.get("location_id")
        
        # Generate new token pair
        token_payload = {
            "userId": user.get("id") or user.get("uid"),
            "email": user.get("email"),
            "role": user.get("role", "member"),
            "permissions": user.get("permissions", []),
            "location_id": location_id
        }
        
        tokens = generate_token_pair(token_payload)
        
        return RefreshTokenResponse(
            access_token=tokens["accessToken"],
            refresh_token=tokens["refreshToken"],
            expires_in=900  # 15 minutes
        )
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Token refresh failed: {str(e)}")


@router.post("/mpin/setup")
async def setup_mpin(mpin_data: MPINSetupRequest, user: dict = Depends(get_current_user)):
    """
    Setup MPIN for the authenticated user.
    """
    try:
        # Validate MPIN (4-6 digits)
        if not mpin_data.mpin.isdigit() or len(mpin_data.mpin) < 4 or len(mpin_data.mpin) > 6:
            raise HTTPException(status_code=400, detail="MPIN must be 4-6 digits")
        
        # Hash MPIN
        mpin_hash = bcrypt.hashpw(mpin_data.mpin.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Update user in database
        user_id = user.get("userId") or user.get("id")
        update_doc("users", user_id, {
            "mpin_hash": mpin_hash,
            "mpin_setup_at": datetime.utcnow().isoformat()
        })
        
        return {"message": "MPIN setup successful", "success": True}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"MPIN setup failed: {str(e)}")


@router.post("/mpin/verify")
async def verify_mpin(mpin_data: MPINVerifyRequest, user: dict = Depends(get_current_user)):
    """
    Verify MPIN and return new access token (for quick login).
    """
    try:
        # Get user from database
        user_id = user.get("userId") or user.get("id")
        user_doc = get_doc("users", user_id)
        
        if not user_doc:
            raise HTTPException(status_code=404, detail="User not found")
        
        mpin_hash = user_doc.get("mpin_hash")
        if not mpin_hash:
            raise HTTPException(status_code=400, detail="MPIN not set up. Please set up MPIN first.")
        
        # Verify MPIN
        is_valid = bcrypt.checkpw(
            mpin_data.mpin.encode('utf-8'),
            mpin_hash.encode('utf-8')
        )
        
        if not is_valid:
            raise HTTPException(status_code=401, detail="Invalid MPIN")
        
        # Get location_id from user document
        location_id = user_doc.get("location_id")
        
        # Generate new token pair for quick login
        token_payload = {
            "userId": user_doc.get("id") or user_doc.get("uid"),
            "email": user_doc.get("email"),
            "role": user_doc.get("role", "member"),
            "permissions": user_doc.get("permissions", []),
            "location_id": location_id
        }
        
        tokens = generate_token_pair(token_payload)
        
        return {
            "access_token": tokens["accessToken"],
            "refresh_token": tokens["refreshToken"],
            "expires_in": 900,
            "success": True
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"MPIN verification failed: {str(e)}")


@router.post("/mpin/change")
async def change_mpin(mpin_data: MPINChangeRequest, user: dict = Depends(get_current_user)):
    """
    Change MPIN (requires old MPIN verification).
    """
    try:
        # Validate new MPIN
        if not mpin_data.new_mpin.isdigit() or len(mpin_data.new_mpin) < 4 or len(mpin_data.new_mpin) > 6:
            raise HTTPException(status_code=400, detail="New MPIN must be 4-6 digits")
        
        # Get user from database
        user_id = user.get("userId") or user.get("id")
        user_doc = get_doc("users", user_id)
        
        if not user_doc:
            raise HTTPException(status_code=404, detail="User not found")
        
        mpin_hash = user_doc.get("mpin_hash")
        if not mpin_hash:
            raise HTTPException(status_code=400, detail="MPIN not set up. Please set up MPIN first.")
        
        # Verify old MPIN
        is_valid = bcrypt.checkpw(
            mpin_data.old_mpin.encode('utf-8'),
            mpin_hash.encode('utf-8')
        )
        
        if not is_valid:
            raise HTTPException(status_code=401, detail="Invalid old MPIN")
        
        # Hash new MPIN
        new_mpin_hash = bcrypt.hashpw(mpin_data.new_mpin.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Update user
        update_doc("users", user_id, {
            "mpin_hash": new_mpin_hash,
            "mpin_changed_at": datetime.utcnow().isoformat()
        })
        
        return {"message": "MPIN changed successfully", "success": True}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"MPIN change failed: {str(e)}")


@router.get("/mpin/status")
async def get_mpin_status(user: dict = Depends(get_current_user)):
    """
    Check if MPIN is set up for the user.
    """
    try:
        user_id = user.get("userId") or user.get("id")
        user_doc = get_doc("users", user_id)
        
        if not user_doc:
            raise HTTPException(status_code=404, detail="User not found")
        
        has_mpin = user_doc.get("mpin_hash") is not None
        
        return {
            "has_mpin": has_mpin,
            "mpin_setup_at": user_doc.get("mpin_setup_at")
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to check MPIN status: {str(e)}")

