from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query, BackgroundTasks
from pydantic import BaseModel, EmailStr
from typing import Optional
import bcrypt
from app.deps import require_roles, get_current_user, get_location_filter
from app.services.supabase import list_docs, create_doc, get_doc, update_doc, delete_doc


router = APIRouter(prefix="/users", tags=["users"])


class UserCreate(BaseModel):
    name: str
    email: EmailStr
    password: str
    role: str
    phone: Optional[str] = None
    location_id: Optional[str] = None
    is_active: bool = True


class UserLocationUpdate(BaseModel):
    location_id: str


class UserRoleUpdate(BaseModel):
    role: str
    location_id: Optional[str] = None


# IMPORTANT: Specific routes must come before parameterized routes
@router.post("")
async def create_user(
    user_data: UserCreate,
    background_tasks: BackgroundTasks,
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """Create a new system user."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Check if email already exists
        existing_users = list_docs("users", limit=1000, where=[("email", "ilike", user_data.email)])
        if existing_users:
            raise HTTPException(status_code=400, detail="User with this email already exists")
        
        # Set location_id from user context if not provided and user is not superadmin
        location_filter = get_location_filter(user)
        location_id = user_data.location_id
        
        # Extract location_id from filter if not provided
        # get_location_filter returns a list of tuples like [("location_id", "eq", "xxx")]
        if not location_id and location_filter and len(location_filter) > 0:
            # Extract location_id from the filter tuple
            location_id = location_filter[0][2] if len(location_filter[0]) > 2 else None
        
        # For non-superadmin users, location_id is required
        if not location_id and user.get("role", "").lower() not in ("superadmin", "super_admin"):
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Hash password
        password_hash = bcrypt.hashpw(user_data.password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Validate role
        valid_roles = ['admin', 'super_admin', 'superadmin', 'accountant', 'front_desk', 'back_office', 
                      'pt_manager', 'trainer', 'nutritionist', 'cafe', 'cafe_staff', 'studio_manager', 
                      'floor_supervisor', 'manager', 'operations', 'maintenance', 'member']
        if user_data.role not in valid_roles:
            raise HTTPException(status_code=400, detail=f"Invalid role: {user_data.role}. Valid roles: {', '.join(valid_roles)}")
        
        # Prepare user data
        new_user_data = {
            "name": user_data.name,
            "email": user_data.email.lower(),  # Store email in lowercase
            "password": password_hash,
            "password_hash": password_hash,  # Also set password_hash for compatibility
            "role": user_data.role,
            "is_active": user_data.is_active,
            # permissions will use database default '[]'
        }
        
        # Add optional fields only if they have values
        # Store phone separately in case we need to retry without it
        phone_value = None
        if user_data.phone and user_data.phone.strip():
            phone_value = user_data.phone.strip()
            new_user_data["phone"] = phone_value
        if location_id:
            new_user_data["location_id"] = location_id
        
        # Don't set created_at/updated_at - let database defaults handle them
        
        # Create user - with fallback if phone causes schema cache error
        try:
            new_user_id = create_doc("users", new_user_data)
        except Exception as create_error:
            error_msg = str(create_error)
            # If it's a PostgREST schema cache error about phone column, try without phone
            if "PGRST204" in error_msg and phone_value and "phone" in error_msg.lower():
                logger.warning(f"PostgREST schema cache error for phone column. Retrying without phone field. Error: {error_msg}")
                # Remove phone from data and retry
                new_user_data_without_phone = {k: v for k, v in new_user_data.items() if k != "phone"}
                new_user_id = create_doc("users", new_user_data_without_phone)
                logger.info(f"User created successfully without phone field. Phone value '{phone_value}' was not saved. Please refresh PostgREST schema cache to enable phone field.")
            else:
                raise
        
        logger.info(f"Created new user: {new_user_id} ({user_data.email})")
        
        # Fetch the created user to return complete data
        created_user = get_doc("users", new_user_id)
        if not created_user:
            raise HTTPException(status_code=500, detail="User created but could not be retrieved")
        
        # Send welcome email with credentials automatically (non-blocking background task)
        try:
            from app.services.email_service import send_email
            from app.services.email_templates import get_user_credentials_email_template
            
            # Fetch location name if location_id is set
            location_name = None
            if location_id:
                try:
                    location = get_doc("locations", location_id)
                    if location:
                        location_name = location.get("name") or location.get("location_name")
                except Exception as loc_error:
                    logger.warning(f"Failed to fetch location name for {location_id}: {str(loc_error)}")
            
            subject, html_content = get_user_credentials_email_template(
                user_name=user_data.name,
                email=user_data.email,
                password=user_data.password,  # Send plain password for first login
                role=user_data.role,
                location_name=location_name
            )
            
            # Create plain text body from HTML (simple extraction)
            import re
            text_body = re.sub(r'<[^>]+>', '', html_content).strip()
            text_body = text_body.replace('&nbsp;', ' ').replace('&amp;', '&').replace('&lt;', '<').replace('&gt;', '>')
            
            # Send email in background (non-blocking, but ensures it's sent)
            async def send_welcome_email():
                try:
                    result = await send_email(
                        to=user_data.email,
                        subject=subject,
                        body=text_body,
                        html=html_content
                    )
                    if result.get("ok"):
                        logger.info(f"✅ Welcome email sent successfully to {user_data.email} (Role: {user_data.role}, Location: {location_name or 'N/A'})")
                    else:
                        logger.warning(f"⚠️ Welcome email failed for {user_data.email}: {result.get('error', 'Unknown error')}")
                except Exception as e:
                    logger.error(f"❌ Error sending welcome email to {user_data.email}: {str(e)}", exc_info=True)
            
            # Add to background tasks (FastAPI will execute this after response is sent)
            background_tasks.add_task(send_welcome_email)
            logger.info(f"Welcome email queued for {user_data.email} (Role: {user_data.role}, Location: {location_name or 'N/A'})")
        except Exception as email_error:
            # Don't fail user creation if email fails
            logger.error(f"Failed to queue welcome email to {user_data.email}: {str(email_error)}", exc_info=True)
        
        # Return created user (without password)
        return {
            "id": created_user.get("id"),
            "name": created_user.get("name"),
            "email": created_user.get("email"),
            "phone": created_user.get("phone"),
            "role": created_user.get("role"),
            "location_id": created_user.get("location_id"),
            "is_active": created_user.get("is_active", True),
            "created_at": created_user.get("created_at"),
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating user: {str(e)}", exc_info=True)
        error_msg = str(e)
        # If it's a PostgREST schema cache error, provide helpful message
        if "PGRST204" in error_msg or ("Could not find" in error_msg and "column" in error_msg.lower()):
            raise HTTPException(
                status_code=500, 
                detail="PostgREST schema cache error. The phone column exists in the database but PostgREST cache needs refresh. Run this SQL in Supabase SQL Editor: NOTIFY pgrst, 'reload schema'; OR go to Settings > API > Click 'Reload Schema' button. Error: " + error_msg
            )
        raise HTTPException(status_code=500, detail=f"Failed to create user: {error_msg}")


@router.get("")
async def list_users(
    limit: int = Query(1000, ge=1, le=10000),  # Increased default limit to 1000, max 10000
    role: str = Query(None, description="Filter by role"),
    search: str = Query(None, description="Search by name or email"),
    location_id: str = Query(None, description="Filter by location (for superadmin)"),
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """List users. Superadmin sees all, others see only their location."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        location_filter = get_location_filter(user)
        where = []
        
        # Filter by location (unless superadmin)
        # get_location_filter returns a list of tuples like [("location_id", "eq", "xxx")]
        # For superadmin, it returns an empty list []
        # Allow explicit location_id parameter for superadmin filtering
        if location_id:
            # Explicit location_id provided (for superadmin filtering)
            where.append(("location_id", "==", location_id))
        elif location_filter and len(location_filter) > 0:
            # Extract location_id from the filter tuple (for regular admins)
            location_id_value = location_filter[0][2] if len(location_filter[0]) > 2 else None
            if location_id_value:
                where.append(("location_id", "==", location_id_value))
        
        # Filter by role
        if role:
            where.append(("role", "==", role))
        
        # Get users - use None if where is empty, otherwise pass the list
        users = list_docs("users", limit=limit, where=where if where else None)
        
        # Ensure users is a list
        if not isinstance(users, list):
            users = []
        
        # Apply search filter (client-side filtering for text search)
        if search:
            search_lower = search.lower()
            users = [
                u for u in users
                if search_lower in (u.get("name") or "").lower()
                or search_lower in (u.get("email") or "").lower()
                or search_lower in (u.get("phone") or "").lower()
            ]
        
        logger.info(f"Returning {len(users)} users (limit={limit}, location_filter={location_filter}, location_id_param={location_id}, where_clauses={len(where)}, user_role={user.get('role')})")
        return users
    except Exception as e:
        logger.error(f"Error fetching users: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch users: {str(e)}")


@router.post("/{uid}/role")
async def set_role(uid: str, role_data: UserRoleUpdate, user: dict = Depends(require_roles("admin", "superadmin"))):
    try:
        role = role_data.role
        location_id = role_data.location_id
        
        # Validate role
        valid_roles = ['admin', 'super_admin', 'superadmin', 'accountant', 'front_desk', 'back_office', 
                      'pt_manager', 'trainer', 'nutritionist', 'cafe', 'cafe_staff', 'studio_manager', 
                      'floor_supervisor', 'manager', 'operations', 'maintenance', 'member']
        if role not in valid_roles:
            raise HTTPException(status_code=400, detail=f"Invalid role: {role}. Valid roles: {', '.join(valid_roles)}")
        
        # Check if user can assign to this location
        user_location_id = user.get("location_id")
        user_role = user.get("role")
        
        # Non-superadmin can only assign users to their own location
        if user_role != "superadmin" and location_id and location_id != user_location_id:
            raise HTTPException(status_code=403, detail="You can only assign users to your own location")
        
        # If location_id not provided and user is not superadmin, use their location
        if not location_id and user_role != "superadmin":
            location_id = user_location_id
        
        update_data = {"role": role, "updated_at": datetime.utcnow().isoformat()}
        if location_id:
            update_data["location_id"] = location_id
        
        update_doc("users", uid, update_data)
        return {"ok": True}
    except HTTPException:
        raise
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/{uid}/location")
async def set_user_location(uid: str, location_data: UserLocationUpdate, user: dict = Depends(require_roles("superadmin", "admin"))):
    """Assign a user to a location. Only superadmin can assign to any location."""
    location_id = location_data.location_id
    user_role = user.get("role")
    user_location_id = user.get("location_id")
    
    # Non-superadmin can only assign to their own location
    if user_role != "superadmin" and location_id != user_location_id:
        raise HTTPException(status_code=403, detail="You can only assign users to your own location")
    
    # Verify location exists
    location_doc = get_doc("locations", location_id)
    if not location_doc:
        raise HTTPException(status_code=404, detail="Location not found")
    
    update_doc("users", uid, {"location_id": location_id, "updated_at": datetime.utcnow().isoformat()})
    return {"ok": True}


@router.delete("/{uid}")
async def delete_user(uid: str, user: dict = Depends(require_roles("admin", "superadmin"))):
    """Delete a user. Superadmin can delete any user, others can only delete users from their location."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Prevent self-deletion
        if uid == user.get("id") or uid == user.get("userId"):
            raise HTTPException(status_code=400, detail="You cannot delete your own account")
        
        # Get the user to be deleted
        user_to_delete = get_doc("users", uid)
        if not user_to_delete:
            raise HTTPException(status_code=404, detail="User not found")
        
        # Check permissions - non-superadmin can only delete users from their location
        user_role = user.get("role")
        user_location_id = user.get("location_id")
        target_user_location_id = user_to_delete.get("location_id")
        
        if user_role != "superadmin":
            if target_user_location_id != user_location_id:
                raise HTTPException(
                    status_code=403, 
                    detail="You can only delete users from your own location"
                )
        
        # Prevent deletion of superadmin users (only superadmin can delete superadmin)
        target_user_role = user_to_delete.get("role")
        if target_user_role in ("superadmin", "super_admin") and user_role != "superadmin":
            raise HTTPException(
                status_code=403,
                detail="Only superadmin can delete superadmin users"
            )
        
        # Before deleting, set NULL for foreign key references that don't have ON DELETE SET NULL
        # This handles tables that still have strict foreign key constraints
        try:
            from app.services.supabase_client import get_client
            supabase = get_client()
            
            # Update merchandise_sales to set sold_by to NULL
            try:
                supabase.table("merchandise_sales").update({"sold_by": None}).eq("sold_by", uid).execute()
                logger.info(f"Updated merchandise_sales references for user {uid}")
            except Exception as merch_error:
                logger.warning(f"Could not update merchandise_sales references: {str(merch_error)}")
            
            # Add other tables with foreign key references here if needed
            # Example: supabase.table("other_table").update({"user_id": None}).eq("user_id", uid).execute()
            
        except Exception as ref_error:
            logger.warning(f"Error updating foreign key references: {str(ref_error)}")
            # Continue with deletion attempt - some constraints might have ON DELETE SET NULL
        
        # Delete the user
        delete_doc("users", uid)
        
        # Log the deletion
        logger.info(f"User {uid} ({user_to_delete.get('email')}) deleted by {user.get('id')} ({user.get('email')})")
        
        # Optionally log to audit trail
        try:
            log_audit_action(
                user_id=user.get("id") or user.get("userId"),
                action_type="delete_user",
                description=f"Deleted user: {user_to_delete.get('name')} ({user_to_delete.get('email')})",
                resource_id=uid
            )
        except Exception as audit_error:
            logger.warning(f"Failed to log audit action: {str(audit_error)}")
        
        return {"ok": True, "message": "User deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error deleting user {uid}: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to delete user: {str(e)}")


@router.get("/audit_trail")
async def get_audit_trail(
    action_type: str = Query(None, description="Filter by action type"),
    limit: int = Query(100, ge=1, le=1000),
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """Get audit trail logs. Superadmin sees all, others see only their location."""
    where = []
    if action_type:
        where.append(("action_type", "==", action_type))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    logs = list_docs("audit_logs", limit=limit, where=where or None)
    return logs


def log_audit_action(user_id: str, action_type: str, description: str, resource_id: str = None, ip_address: str = None):
    """Helper function to log audit actions"""
    log_data = {
        "user_id": user_id,
        "user_name": None,  # Can be populated from user profile
        "action_type": action_type,
        "description": description,
        "resource_id": resource_id,
        "ip_address": ip_address,
        "timestamp": datetime.utcnow().isoformat()
    }
    create_doc("audit_logs", log_data)
