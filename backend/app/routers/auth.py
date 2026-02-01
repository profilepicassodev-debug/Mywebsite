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
    requires_password_change: bool = False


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
        logger.info(f"User found: id={user.get('id')}, role={user.get('role')}, email={user.get('email')}, is_active={user.get('is_active')}")
        
        # Check if user is active
        if not user.get("is_active", True):
            logger.warning(f"User {login_data.email} is not active")
            raise HTTPException(status_code=401, detail="Account is inactive. Please contact administrator.")
        
        # Verify password - check both 'password' and 'password_hash' fields
        stored_password_hash = user.get("password") or user.get("password_hash")
        if not stored_password_hash:
            logger.warning(f"User {login_data.email} (id: {user.get('id')}) has no password set. Available fields: {list(user.keys())}")
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        logger.info(f"Password field found: length={len(stored_password_hash)}, starts_with_$2b={stored_password_hash.startswith('$2b$') if stored_password_hash else False}")
        
        # Check if password is hashed (starts with $2b$ for bcrypt)
        if stored_password_hash.startswith("$2b$"):
            try:
                is_valid = bcrypt.checkpw(
                    login_data.password.encode('utf-8'),
                    stored_password_hash.encode('utf-8')
                )
                logger.info(f"Password verification (bcrypt): {is_valid}")
                if not is_valid:
                    logger.warning(f"Bcrypt password check failed for user: {login_data.email}")
            except Exception as bcrypt_error:
                logger.error(f"Bcrypt verification error: {str(bcrypt_error)}", exc_info=True)
                is_valid = False
        else:
            # Legacy plain text password (for migration)
            is_valid = stored_password_hash == login_data.password
            logger.info(f"Password verification (plain text): {is_valid}")
            if not is_valid:
                logger.warning(f"Plain text password check failed for user: {login_data.email}")
        
        if not is_valid:
            logger.warning(f"Invalid password for user: {login_data.email}")
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        # Check if this is first-time login (password is default "xlgym123")
        default_password_hash = bcrypt.hashpw("xlgym123".encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        # Check if stored password matches default password
        is_default_password = False
        if stored_password_hash.startswith("$2b$"):
            try:
                is_default_password = bcrypt.checkpw("xlgym123".encode('utf-8'), stored_password_hash.encode('utf-8'))
            except Exception:
                is_default_password = False
        else:
            is_default_password = stored_password_hash == "xlgym123"
        
        requires_password_change = is_default_password
        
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
            "location_id": location_id,
            "requires_password_change": requires_password_change
        }
        
        return LoginResponse(
            access_token=tokens["accessToken"],
            refresh_token=tokens["refreshToken"],
            expires_in=900,  # 15 minutes in seconds
            user=user_response,
            requires_password_change=requires_password_change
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
        import logging
        logger = logging.getLogger(__name__)
        
        payload = verify_refresh_token(refresh_data.refresh_token)
        if not payload:
            logger.warning("Refresh token verification failed")
            raise HTTPException(
                status_code=401, 
                detail="Invalid or expired refresh token. Please log in again."
            )
        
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


@router.post("/test-password")
async def test_password_hash(email: str, password: str):
    """
    Test endpoint to verify password hash matches password.
    This endpoint does NOT require authentication.
    WARNING: This is for debugging only - remove in production!
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Find user
        users = list_docs("users", limit=1, where=[("email", "ilike", email)])
        if not users:
            users = list_docs("users", limit=1, where=[("email", "==", email)])
        
        if not users:
            return {
                "success": False,
                "message": "User not found",
                "email": email
            }
        
        user = users[0]
        stored_password_hash = user.get("password") or user.get("password_hash")
        
        if not stored_password_hash:
            return {
                "success": False,
                "message": "User has no password set",
                "email": email
            }
        
        # Test bcrypt verification
        is_valid = False
        try:
            if stored_password_hash.startswith("$2b$"):
                is_valid = bcrypt.checkpw(
                    password.encode('utf-8'),
                    stored_password_hash.encode('utf-8')
                )
            else:
                is_valid = stored_password_hash == password
        except Exception as e:
            return {
                "success": False,
                "message": f"Error verifying password: {str(e)}",
                "email": email,
                "password_hash_preview": stored_password_hash[:30] if stored_password_hash else None
            }
        
        expected_hash = "$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu"
        
        return {
            "success": True,
            "email": email,
            "password_matches": is_valid,
            "password_hash_format": "bcrypt" if stored_password_hash.startswith("$2b$") else "plain",
            "password_hash_length": len(stored_password_hash) if stored_password_hash else 0,
            "password_hash_preview": stored_password_hash[:30] + "..." if len(stored_password_hash) > 30 else stored_password_hash,
            "expected_hash": expected_hash,
            "hash_equals_expected": stored_password_hash == expected_hash,
            "user_role": user.get("role"),
            "user_active": user.get("is_active"),
            "user_id": user.get("id")
        }
    except Exception as e:
        logger.error(f"Error in test-password: {str(e)}", exc_info=True)
        return {
            "success": False,
            "message": f"Error: {str(e)}"
        }


@router.get("/check-users")
async def check_users():
    """
    Simple endpoint to check if ANY users exist in the database.
    This endpoint does NOT require authentication.
    """
    from app.services.supabase import list_docs
    
    try:
        # Get all users (limit 100)
        all_users = list_docs("users", limit=100)
        
        # Get superadmin specifically
        superadmin_users = list_docs("users", limit=10, where=[("email", "==", "superadmin@thexlgym.com")])
        
        return {
            "total_users": len(all_users) if all_users else 0,
            "superadmin_exists": len(superadmin_users) > 0 if superadmin_users else False,
            "all_user_emails": [u.get("email") for u in (all_users or [])][:20],  # First 20 emails
            "superadmin_details": superadmin_users[0] if superadmin_users and len(superadmin_users) > 0 else None
        }
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error checking users: {str(e)}", exc_info=True)
        return {
            "error": str(e),
            "total_users": 0,
            "superadmin_exists": False
        }


class RegisterRequest(BaseModel):
    name: str
    email: EmailStr
    password: str
    password_confirmation: str
    phone: Optional[str] = None
    role: str = "member"


class ForgotPasswordRequest(BaseModel):
    email: EmailStr


class ChangePasswordRequest(BaseModel):
    current_password: Optional[str] = None
    new_password: str
    new_password_confirmation: str


class ResetPasswordRequest(BaseModel):
    token: str
    email: str
    password: str
    password_confirmation: str


@router.post("/register")
async def register_user(register_data: RegisterRequest):
    """
    Public endpoint to register a new user account.
    Currently only supports member registration (role='member').
    This endpoint does NOT require authentication.
    
    Args:
        register_data: Registration data including name, email, password, etc.
    
    Returns:
        User account information with success message
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Validate role - only allow 'member' for public registration
        if register_data.role != "member":
            raise HTTPException(
                status_code=400, 
                detail="Public registration only supports 'member' role. Other roles must be created by admin."
            )
        
        # Validate password confirmation
        if register_data.password != register_data.password_confirmation:
            raise HTTPException(status_code=400, detail="Password and password confirmation do not match")
        
        # Validate password strength
        if len(register_data.password) < 8:
            raise HTTPException(status_code=400, detail="Password must be at least 8 characters long")
        
        # Check if email already exists in users table
        existing_users = list_docs("users", limit=1, where=[("email", "ilike", register_data.email)])
        if existing_users:
            raise HTTPException(status_code=400, detail="An account with this email already exists")
        
        # Hash password
        password_hash = bcrypt.hashpw(register_data.password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Prepare user data
        new_user_data = {
            "email": register_data.email.lower().strip(),
            "password": password_hash,
            "name": register_data.name.strip(),
            "phone": register_data.phone.strip() if register_data.phone else None,
            "role": "member",
            "is_active": True,
            "permissions": [],
            "created_at": datetime.utcnow().isoformat(),
            "updated_at": datetime.utcnow().isoformat(),
        }
        
        # Create user in users table
        user_id = create_doc("users", new_user_data)
        
        logger.info(f"New member registered: {register_data.email} (ID: {user_id})")
        
        return {
            "success": True,
            "message": "Account created successfully. Please sign in.",
            "user_id": user_id,
            "email": register_data.email,
            "name": register_data.name,
            "role": "member"
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error during user registration: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Registration failed: {str(e)}")


@router.post("/forgot-password")
async def forgot_password(request: ForgotPasswordRequest):
    """
    Request password reset - sends reset email with token.
    This endpoint does NOT require authentication.
    """
    import logging
    import secrets
    import os
    from datetime import timedelta
    from app.services.email_service import send_email
    
    logger = logging.getLogger(__name__)
    
    try:
        # Find user by email
        users = list_docs("users", limit=1, where=[("email", "ilike", request.email)])
        if not users:
            users = list_docs("users", limit=1, where=[("email", "==", request.email)])
        
        # Always return success to prevent email enumeration attacks
        # But only send email if user exists
        if not users:
            logger.warning(f"Password reset requested for non-existent email: {request.email}")
            return {
                "success": True,
                "message": "If an account exists with this email, a password reset link has been sent."
            }
        
        user = users[0]
        user_id = user.get("id")
        
        # Check if user is active
        if not user.get("is_active", True):
            return {
                "success": True,
                "message": "If an account exists with this email, a password reset link has been sent."
            }
        
        # Generate secure reset token (32 character hex string)
        reset_token = secrets.token_urlsafe(32)
        
        # Set expiration to 1 hour from now
        expires_at = datetime.utcnow() + timedelta(hours=1)
        
        # Store reset token in user document
        update_doc("users", user_id, {
            "password_reset_token": reset_token,
            "password_reset_expires": expires_at.isoformat(),
            "updated_at": datetime.utcnow().isoformat()
        })
        
        # Get app URL from environment or use default
        app_url = os.getenv("APP_URL", os.getenv("FRONTEND_URL", "https://thexlgym.com"))
        if app_url.endswith("/"):
            app_url = app_url[:-1]
        
        # For mobile app, use deep link format; for web, use regular URL
        # Mobile apps can handle both formats
        mobile_app_url = os.getenv("MOBILE_APP_URL", app_url)
        if mobile_app_url.endswith("/"):
            mobile_app_url = mobile_app_url[:-1]
        
        # Create reset URL - use web URL format that works for both web and mobile
        # Mobile apps can intercept this URL and handle it as a deep link
        reset_url = f"{app_url}/reset-password?token={reset_token}&email={request.email}"
        
        # Also provide a direct deep link for mobile apps (if configured)
        mobile_deep_link = f"thexlgym://reset-password?token={reset_token}&email={request.email}"
        
        # Prepare email content using professional template
        user_name = user.get("name", "User")
        from app.services.email_templates import get_email_base_template, CONTACT_EMAIL
        
        subject = "Reset Your Password - TheXL Gym"
        greeting = f"Dear {user_name},"
        
        main_content = f"""
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            We received a request to reset your password for your <strong style="color: #87CEEB;">TheXL Gym</strong> account.
        </p>
        
        <p style="margin: 0 0 25px 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            Click the button below to reset your password. This link will expire in <strong>1 hour</strong>.
        </p>
        
        <div style="background: linear-gradient(135deg, rgba(135, 206, 235, 0.08) 0%, rgba(91, 168, 211, 0.08) 100%); border-radius: 10px; padding: 25px; margin: 25px 0; border: 2px solid rgba(135, 206, 235, 0.2);">
            <table role="presentation" cellspacing="0" cellpadding="0" border="0" width="100%" style="border-collapse: collapse;">
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Reset Link:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 14px; color: #87CEEB; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right; word-break: break-all;">
                        <a href="{reset_url}" style="color: #87CEEB; text-decoration: underline;">{reset_url}</a>
                    </td>
                </tr>
                <tr>
                    <td style="padding: 12px 15px; font-size: 15px; color: #4a5568; border-bottom: 1px solid rgba(135, 206, 235, 0.15); background-color: rgba(255, 255, 255, 0.5);">
                        <strong style="color: #2d3748;">Expires In:</strong>
                    </td>
                    <td style="padding: 12px 15px; font-size: 15px; color: #2d3748; font-weight: 600; border-bottom: 1px solid rgba(135, 206, 235, 0.15); text-align: right;">
                        1 Hour
                    </td>
                </tr>
            </table>
                </div>
        
        <div style="background: linear-gradient(135deg, rgba(239, 68, 68, 0.05) 0%, rgba(220, 38, 38, 0.05) 100%); border-radius: 8px; padding: 20px; margin: 25px 0; border-left: 4px solid #EF4444;">
            <p style="margin: 0; font-size: 15px; color: #2d3748; line-height: 1.7;">
                <strong style="color: #DC2626;">🔒 Security Notice:</strong><br>
                If you didn't request a password reset, please ignore this email. Your password will remain unchanged. If you have concerns about your account security, please contact us immediately.
            </p>
            </div>
        
        <p style="margin: 25px 0 0 0; font-size: 16px; color: #2d3748; line-height: 1.7;">
            <strong>Mobile App Users:</strong> If you're using the mobile app, you can also use this link: <a href="{mobile_deep_link}" style="color: #87CEEB; text-decoration: none; font-weight: 600;">Open in App</a>
        </p>
        """
        
        footer_text = "If you have any questions or need assistance, please contact us at " + CONTACT_EMAIL
        
        html_body = get_email_base_template(
            title="Reset Your Password",
            greeting=greeting,
            main_content=main_content,
            footer_text=footer_text,
            cta_text="Reset Password",
            cta_link=reset_url
        )
        
        text_body = f"""
        Reset Your Password - TheXL Gym
        
        Hi {user_name},
        
        We received a request to reset your password for your TheXL Gym account.
        
        Click this link to reset your password:
        {reset_url}
        
        Mobile App Users: If you're using the mobile app, use this link:
        {mobile_deep_link}
        
        This link will expire in 1 hour.
        
        If you didn't request a password reset, please ignore this email. Your password will remain unchanged.
        
        ---
        This is an automated message from TheXL Gym. Please do not reply to this email.
        """
        
        # Send email
        email_result = await send_email(
            to=request.email,
            subject=subject,
            body=text_body,
            html=html_body
        )
        
        if email_result.get("ok"):
            logger.info(f"Password reset email sent to {request.email}")
            return {
                "success": True,
                "message": "Password reset link has been sent to your email address.",
                "ok": True
            }
        else:
            logger.error(f"Failed to send password reset email: {email_result.get('error')}")
            # Still return success to prevent information leakage
            return {
                "success": True,
                "message": "If an account exists with this email, a password reset link has been sent."
            }
        
    except Exception as e:
        logger.error(f"Error in forgot password: {str(e)}", exc_info=True)
        # Return success to prevent email enumeration
        return {
            "success": True,
            "message": "If an account exists with this email, a password reset link has been sent."
        }


@router.post("/reset-password")
async def reset_password(request: ResetPasswordRequest):
    """
    Reset password using token from email.
    This endpoint does NOT require authentication.
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Validate password confirmation
        if request.password != request.password_confirmation:
            raise HTTPException(status_code=400, detail="Password and password confirmation do not match")
        
        # Validate password strength
        if len(request.password) < 8:
            raise HTTPException(status_code=400, detail="Password must be at least 8 characters long")
        
        # Find user by email
        users = list_docs("users", limit=1, where=[("email", "ilike", request.email)])
        if not users:
            users = list_docs("users", limit=1, where=[("email", "==", request.email)])
        
        if not users:
            raise HTTPException(status_code=400, detail="Invalid reset token or email")
        
        user = users[0]
        user_id = user.get("id")
        
        # Check reset token
        stored_token = user.get("password_reset_token")
        token_expires = user.get("password_reset_expires")
        
        if not stored_token or stored_token != request.token:
            raise HTTPException(status_code=400, detail="Invalid or expired reset token")
        
        # Check if token has expired
        if token_expires:
            try:
                expires_datetime = datetime.fromisoformat(token_expires.replace('Z', '+00:00'))
                if expires_datetime < datetime.utcnow():
                    raise HTTPException(status_code=400, detail="Reset token has expired. Please request a new one.")
            except (ValueError, TypeError) as e:
                logger.warning(f"Error parsing token expiration: {e}")
                # If we can't parse expiration, allow reset but log warning
        
        # Hash new password
        password_hash = bcrypt.hashpw(request.password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Update password and clear reset token
        update_doc("users", user_id, {
            "password": password_hash,
            "password_hash": password_hash,  # Also update legacy field
            "password_reset_token": None,
            "password_reset_expires": None,
            "updated_at": datetime.utcnow().isoformat()
        })
        
        logger.info(f"Password reset successful for user: {request.email}")
        
        return {
            "success": True,
            "ok": True,
            "message": "Password has been reset successfully. Please log in with your new password."
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in reset password: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to reset password: {str(e)}")


@router.post("/change-password")
async def change_password(request: ChangePasswordRequest, user=Depends(get_current_user)):
    """
    Change password for authenticated user (first-time login or regular change).
    This endpoint requires authentication.
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        current_password = request.current_password
        new_password = request.new_password
        new_password_confirmation = request.new_password_confirmation
        
        if not new_password or not new_password_confirmation:
            raise HTTPException(status_code=400, detail="New password and confirmation are required")
        
        # Only require current_password if not using default password
        if not use_default_password and not current_password:
            raise HTTPException(status_code=400, detail="Current password is required")
        
        # Validate password confirmation
        if new_password != new_password_confirmation:
            raise HTTPException(status_code=400, detail="New password and confirmation do not match")
        
        # Validate password strength
        if len(new_password) < 8:
            raise HTTPException(status_code=400, detail="Password must be at least 8 characters long")
        
        # Get current user
        user_id = user.get("userId") or user.get("id")
        if not user_id:
            raise HTTPException(status_code=401, detail="User not authenticated")
        
        # Get user from database
        current_user = get_doc("users", user_id)
        if not current_user:
            raise HTTPException(status_code=404, detail="User not found")
        
        # Check if user is using default password (first-time login)
        use_default_password = current_user.get("use_default_password", False)
        
        # If using default password, allow change without verifying current password
        if not use_default_password:
            if not current_password:
                raise HTTPException(status_code=400, detail="Current password is required")
            # Verify current password for regular password changes
        stored_password_hash = current_user.get("password") or current_user.get("password_hash")
        if not stored_password_hash:
            raise HTTPException(status_code=400, detail="No password set for this account")
        
        # Check if password is hashed
        if stored_password_hash.startswith("$2b$"):
            is_valid = bcrypt.checkpw(
                current_password.encode('utf-8'),
                stored_password_hash.encode('utf-8')
            )
        else:
            # Legacy plain text password
            is_valid = stored_password_hash == current_password
        
        if not is_valid:
            raise HTTPException(status_code=401, detail="Current password is incorrect")
        
        # Hash new password
        new_password_hash = bcrypt.hashpw(new_password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Update password and clear default password flag
        update_doc("users", user_id, {
            "password": new_password_hash,
            "password_hash": new_password_hash,  # Also update legacy field
            "use_default_password": False,  # Clear the flag after password change
            "updated_at": datetime.utcnow().isoformat()
        })
        
        logger.info(f"Password changed successfully for user: {user.get('email')}")
        
        return {
            "success": True,
            "ok": True,
            "message": "Password has been changed successfully."
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in change password: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to change password: {str(e)}")


@router.get("/users-for-login")
async def get_users_for_login():
    """
    Public endpoint to get users for login page seeding.
    Returns user information without sensitive data (no passwords).
    This endpoint does NOT require authentication - used for development/testing login seeding.
    
    Returns: List of users with email, name, role, location_id, location_name, phone, is_active
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Get all active users (limit 200 for login seeding)
        users = list_docs("users", limit=200, where=[("is_active", "==", True)])
        
        if not users:
            users = []
        
        # Get all locations for mapping location_id to location name
        locations = list_docs("locations", limit=100)
        locations_map = {}
        if locations:
            locations_map = {loc.get("id"): loc.get("name") for loc in locations if loc.get("id")}
        
        # Map users and include location name, exclude sensitive data
        safe_users = []
        for user in users:
            location_id = user.get("location_id")
            location_name = locations_map.get(location_id) if location_id else None
            
            safe_users.append({
                "id": user.get("id"),
                "email": user.get("email"),
                "name": user.get("name"),
                "role": user.get("role"),
                "location_id": location_id,
                "location_name": location_name,
                "phone": user.get("phone"),
                "is_active": user.get("is_active", True),
            })
        
        logger.info(f"Returning {len(safe_users)} users for login seeding (public endpoint)")
        return safe_users
        
    except Exception as e:
        logger.error(f"Error fetching users for login: {str(e)}", exc_info=True)
        # Return empty list on error instead of raising exception
        return []


@router.get("/diagnostic")
async def auth_diagnostic():
    """
    Diagnostic endpoint to check JWT configuration and user status.
    This endpoint does NOT require authentication.
    """
    import os
    import bcrypt
    from app.jwt_utils import JWT_SECRET, JWT_REFRESH_SECRET
    from app.services.supabase import list_docs
    
    jwt_secret_from_env = os.getenv("JWT_SECRET")
    jwt_refresh_secret_from_env = os.getenv("JWT_REFRESH_SECRET")
    
    # Expected password and hash
    expected_password = "TheXL@Gym2024!Secure"
    expected_hash = "$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu"
    
    # Check if superadmin user exists
    superadmin_exists = False
    superadmin_has_password = False
    superadmin_is_active = False
    superadmin_error = None
    password_hash_match = False
    password_verification_result = None
    stored_hash_preview = None
    stored_hash_equals_expected = False
    
    try:
        users = list_docs("users", limit=10, where=[("email", "==", "superadmin@thexlgym.com")])
        superadmin_exists = len(users) > 0 if users else False
        
        if superadmin_exists and users:
            user = users[0]
            stored_password_hash = user.get("password") or user.get("password_hash")
            superadmin_has_password = bool(stored_password_hash)
            superadmin_is_active = user.get("is_active", True)
            
            if stored_password_hash:
                stored_hash_preview = stored_password_hash[:30] + "..." if len(stored_password_hash) > 30 else stored_password_hash
                stored_hash_equals_expected = stored_password_hash == expected_hash
                
                # Test if the stored hash matches the expected password
                try:
                    if stored_password_hash.startswith("$2b$"):
                        password_verification_result = bcrypt.checkpw(
                            expected_password.encode('utf-8'),
                            stored_password_hash.encode('utf-8')
                        )
                        password_hash_match = password_verification_result
                except Exception as bcrypt_error:
                    password_verification_result = f"bcrypt error: {str(bcrypt_error)}"
    except Exception as e:
        superadmin_error = str(e)
    
    return {
        "jwt_secret_set": bool(jwt_secret_from_env),
        "jwt_secret_is_default": JWT_SECRET == "your-super-secret-jwt-key-change-this-in-production",
        "jwt_secret_length": len(JWT_SECRET) if JWT_SECRET else 0,
        "jwt_refresh_secret_set": bool(jwt_refresh_secret_from_env),
        "jwt_refresh_secret_is_default": JWT_REFRESH_SECRET == "your-super-secret-refresh-key-change-this-in-production",
        "jwt_refresh_secret_length": len(JWT_REFRESH_SECRET) if JWT_REFRESH_SECRET else 0,
        "superadmin_user": {
            "exists": superadmin_exists,
            "has_password": superadmin_has_password,
            "is_active": superadmin_is_active,
            "error": superadmin_error,
            "password_hash_preview": stored_hash_preview,
            "password_hash_equals_expected": stored_hash_equals_expected,
            "password_verification": password_hash_match,
            "password_verification_details": password_verification_result
        },
        "expected_hash": expected_hash,
        "message": "Set JWT_SECRET and JWT_REFRESH_SECRET environment variables on your deployment platform (e.g., Vercel) if they are using default values",
        "note": "This endpoint does not expose the actual secret values for security reasons",
        "default_credentials": {
            "email": "superadmin@thexlgym.com",
            "password": "TheXL@Gym2024!Secure"
        }
    }

