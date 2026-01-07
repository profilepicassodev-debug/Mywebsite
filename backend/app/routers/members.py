from fastapi import APIRouter, Depends, HTTPException, Query
from datetime import datetime
from app.models.schemas import MemberCreate, Member
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/members", tags=["members"])


def map_payload_to_schema(payload: dict) -> dict:
    """
    Map frontend payload to database schema fields.
    Handles field name mismatches and stores extra fields in JSONB.
    """
    mapped = {}
    
    # Direct mappings to schema fields
    direct_fields = [
        'id', 'first_name', 'last_name', 'email', 'phone', 'date_of_birth',
        'gender', 'address', 'membership_plan', 'membership_status',
        'start_date', 'end_date', 'payment_plan', 'amount', 'location_id',
        'trainer_id', 'created_by', 'registered_by', 'registration_source',
        'enquiry_id', 'profile_picture', 'id_proof', 'tags', 'notes',
        'status', 'sr_no', 'membership_id', 'emergency_contact', 'emergency_phone'
    ]
    
    for field in direct_fields:
        if field in payload and payload[field] is not None:
            mapped[field] = payload[field]
    
    # Field name mappings (frontend -> database)
    field_mappings = {
        'membership_type': 'membership_plan',
        'membership_start': 'start_date',
        'emergency_contact_name': 'emergency_contact',
        'emergency_contact_phone': 'emergency_phone',
    }
    
    for frontend_field, db_field in field_mappings.items():
        if frontend_field in payload and payload[frontend_field] is not None:
            mapped[db_field] = payload[frontend_field]
    
    # Fields that should go in documents JSONB (not in schema)
    extra_fields_for_documents = [
        'city', 'state', 'pin_code', 'zip_code', 'occupation', 'instagram_id', 'insta_id',
        'marital_status', 'anniversary', 'physician_name', 'physician_phone',
        'package_includes', 'interested_in', 'references', 'medical_history',
        'service_consents', 'additional_details', 'new_member_checklist',
        'fitness_goals', 'workout_frequency', 'workout_experience',
        'emergency_contact_relation', 'emergencyContactRelation',
        'has_medical_condition', 'medical_conditions', 'medications', 'injuries',
        'fitnessGoals', 'workoutFrequency', 'workoutExperience'
    ]
    
    documents_data = {}
    for field in extra_fields_for_documents:
        if field in payload and payload[field] is not None:
            documents_data[field] = payload[field]
    
    # Also include any nested objects that should go in documents
    nested_objects = ['package_includes', 'interested_in', 'medical_history', 
                     'service_consents', 'additional_details', 'references']
    for obj_name in nested_objects:
        if obj_name in payload and payload[obj_name] is not None:
            documents_data[obj_name] = payload[obj_name]
    
    # Merge with existing documents data
    if 'documents' in payload and isinstance(payload['documents'], dict):
        documents_data.update(payload['documents'])
    
    # Only add documents field if we have data
    if documents_data:
        mapped['documents'] = documents_data
    
    # Store complete form data in registration_form_data JSONB
    if 'registration_form_data' in payload:
        mapped['registration_form_data'] = payload['registration_form_data']
    
    # Handle full_name if provided (split into first_name/last_name)
    if 'full_name' in payload and payload['full_name'] and not mapped.get('first_name'):
        name_parts = payload['full_name'].split(" ", 1)
        mapped['first_name'] = name_parts[0]
        mapped['last_name'] = name_parts[1] if len(name_parts) > 1 else ""
    
    # Handle name field (alternative to full_name)
    if 'name' in payload and payload['name'] and not mapped.get('first_name'):
        name_parts = payload['name'].split(" ", 1)
        mapped['first_name'] = name_parts[0]
        mapped['last_name'] = name_parts[1] if len(name_parts) > 1 else ""
    
    return mapped


@router.post("", response_model=dict)
async def create_member(payload: dict, user=Depends(get_current_user)):
    """
    Create a new member with comprehensive form data.
    Accepts full member registration payload including all form fields.
    Maps frontend fields to database schema.
    """
    import logging
    from app.services.supabase_client import get_admin_client
    
    logger = logging.getLogger(__name__)
    
    try:
        # Log original payload for debugging
        logger.info(f"Received member creation payload with keys: {list(payload.keys())}")
        
        # Map payload to database schema
        mapped_payload = map_payload_to_schema(payload)
        
        # Validate required fields after mapping
        if not mapped_payload.get("first_name"):
            raise HTTPException(status_code=422, detail="Name is required (first_name, name, or full_name)")
        if not mapped_payload.get("phone"):
            raise HTTPException(status_code=422, detail="Phone is required")
        
        # Set default status
        if not mapped_payload.get("status"):
            mapped_payload["status"] = "active"
        if not mapped_payload.get("membership_status"):
            mapped_payload["membership_status"] = "active"
        
        # Set location_id from user context if not provided
        if not mapped_payload.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                mapped_payload["location_id"] = location_id
            elif user.get("role") not in ("superadmin", "super_admin"):
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Set created_by from user context (consistent with enquiries endpoint)
        if not mapped_payload.get("created_by") and not mapped_payload.get("registered_by"):
            user_id = user.get("userId") or user.get("id")
            if user_id:
                mapped_payload["created_by"] = user_id
                mapped_payload["registered_by"] = user_id
        
        # Handle membership_id uniqueness - if duplicate, generate a new one
        if mapped_payload.get("membership_id"):
            supabase = get_admin_client()
            # Check if membership_id already exists
            existing_check = supabase.table("members").select("id").eq("membership_id", mapped_payload["membership_id"]).execute()
            if existing_check.data and len(existing_check.data) > 0:
                logger.warning(f"Duplicate membership_id detected: {mapped_payload['membership_id']}, will try to generate new one")
                # Try to get next available ID by finding max membership_id
                max_result = supabase.table("members").select("membership_id").order("membership_id", desc=True).limit(1).execute()
                if max_result.data and len(max_result.data) > 0:
                    max_id = max_result.data[0].get("membership_id", "")
                    # Extract numeric part from TG0000XXXX format
                    if max_id.startswith("TG0000"):
                        try:
                            numeric_part = int(max_id[6:])  # Get part after "TG0000"
                            next_numeric = numeric_part + 1
                            mapped_payload["membership_id"] = f"TG0000{next_numeric:04d}"
                            logger.info(f"Generated new membership_id: {mapped_payload['membership_id']}")
                        except ValueError:
                            logger.error(f"Failed to parse membership_id: {max_id}")
                else:
                    # Fallback: use count + 1
                    count_result = supabase.table("members").select("id", count="exact").execute()
                    count = count_result.count if hasattr(count_result, 'count') else (len(count_result.data or []) if count_result.data else 0)
                    mapped_payload["membership_id"] = f"TG0000{count + 1:04d}"
                    logger.info(f"Generated membership_id from count: {mapped_payload['membership_id']}")
        
        # Don't set timestamps - let database defaults handle them (created_at, updated_at)
        
        logger.info(f"Creating member with mapped payload - membership_id: {mapped_payload.get('membership_id')}, first_name: {mapped_payload.get('first_name')}, keys: {list(mapped_payload.keys())}")
        new_id = create_doc("members", mapped_payload)
        logger.info(f"Member created successfully with id: {new_id}")
        
        # Auto-create user account for member if email is provided
        member_email = mapped_payload.get('email')
        if member_email:
            try:
                import bcrypt
                from app.services.supabase import list_docs, create_doc
                
                # Check if user already exists
                existing_users = list_docs("users", limit=1, where=[("email", "ilike", member_email)])
                
                if not existing_users:
                    # Create user account with default password "xlgym123"
                    default_password = "xlgym123"
                    password_hash = bcrypt.hashpw(default_password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
                    
                    member_name = f"{mapped_payload.get('first_name', '')} {mapped_payload.get('last_name', '')}".strip() or mapped_payload.get('name', 'Member')
                    
                    user_data = {
                        "email": member_email.lower().strip(),
                        "password": password_hash,
                        "name": member_name,
                        "phone": mapped_payload.get('phone'),
                        "role": "member",
                        "is_active": True,
                        "permissions": [],
                        "location_id": mapped_payload.get('location_id'),
                        "member_id": new_id,  # Link user to member
                        "created_at": datetime.utcnow().isoformat(),
                        "updated_at": datetime.utcnow().isoformat()
                    }
                    
                    user_id = create_doc("users", user_data)
                    logger.info(f"Auto-created user account for member {new_id}: {member_email} (User ID: {user_id})")
                else:
                    logger.info(f"User account already exists for email: {member_email}")
            except Exception as user_error:
                # Don't fail member creation if user creation fails
                logger.warning(f"Failed to auto-create user account for member {new_id}: {str(user_error)}")
        
        # Create notification and send welcome email
        try:
            from app.services.notifications import send_email
            from app.services.notification_helper import create_notifications_for_location_admins
            
            # Get member details for notification and email
            member_name = f"{mapped_payload.get('first_name', '')} {mapped_payload.get('last_name', '')}".strip() or mapped_payload.get('name', 'New Member')
            member_email = mapped_payload.get('email')
            member_location_id = mapped_payload.get('location_id')
            
            # Create notifications for location admins
            if member_location_id:
                create_notifications_for_location_admins(
                    title="New Member Registered",
                    body=f"{member_name} has been registered successfully",
                    location_id=member_location_id,
                    notification_type="success",
                    member_id=new_id
                )
            else:
                # Fallback: create a general notification if no location
                from app.services.notification_helper import create_notification
                create_notification(
                    title="New Member Registered",
                    body=f"{member_name} has been registered successfully",
                    notification_type="success",
                    member_id=new_id
                )
            logger.info(f"Notifications created for new member registration: {new_id}")
            
            # Send welcome email to member if email is available (background task, don't block)
            if member_email:
                try:
                    from app.services.email_templates import get_welcome_email_template
                    
                    # Get professional HTML email template
                    email_subject, email_html = get_welcome_email_template(
                        member_name=member_name,
                        membership_id=mapped_payload.get('membership_id'),
                        membership_type=mapped_payload.get('membership_plan') or mapped_payload.get('membership_type', 'Standard'),
                        start_date=mapped_payload.get('start_date')
                    )
                    
                    # Plain text fallback
                    email_body = f"""
Dear {member_name},

Welcome to TheXL Gym! We're thrilled to have you as a member.

Your membership details:
- Membership ID: {mapped_payload.get('membership_id', 'N/A')}
- Membership Type: {mapped_payload.get('membership_plan', mapped_payload.get('membership_type', 'Standard'))}
- Start Date: {mapped_payload.get('start_date', 'N/A')}

We're excited to be part of your fitness journey. If you have any questions, feel free to reach out to us.

Best regards,
TheXL Gym Team
                    """
                    
                    # Send welcome email with HTML template
                    await send_email(
                        to=member_email,
                        subject=email_subject,
                        body=email_body.strip(),
                        html=email_html
                    )
                    logger.info(f"Welcome email sent to {member_email} for member {new_id}")
                except Exception as email_error:
                    logger.warning(f"Failed to send welcome email for member {new_id}: {str(email_error)}")
        except Exception as notif_error:
            # Don't fail member creation if notification/email fails
            logger.warning(f"Failed to create notification/email for member {new_id}: {str(notif_error)}")
        
        return {"id": new_id}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating member: {str(e)}", exc_info=True)
        error_msg = str(e)
        # Check if it's a unique constraint violation
        if "unique" in error_msg.lower() or "duplicate" in error_msg.lower() or "23505" in error_msg:
            raise HTTPException(status_code=409, detail=f"Member with this membership ID or data already exists: {error_msg}")
        raise HTTPException(status_code=500, detail=f"Failed to create member: {error_msg}")


@router.get("/{member_id}", response_model=Member | dict)
async def get_member(member_id: str, user=Depends(get_current_user)):
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    # Check location access (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    return doc


@router.get("", response_model=dict)
async def list_members(
    search: str = Query(None),
    status: str = Query(None),
    location_id: str = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(50, ge=1, le=10000),  # Increased to 10000 to allow fetching all members (current: ~1834)
    user=Depends(get_current_user)
):
    """Get all members with optional filters and pagination. Returns paginated response with data and pagination info."""
    import logging
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Use explicit location_id if provided (for super admins), otherwise use user's location
        final_location = location_id if location_id else location_filter
        
        # Validate pagination parameters
        page = max(1, page)
        limit = max(1, min(10000, limit))  # Allow up to 10000 per page to fetch all members (current: ~1834)
        offset = (page - 1) * limit
        
        # When search is active, we need to fetch all results, filter, then paginate
        # When search is not active, use server-side pagination for better performance
        if search:
            # For search: fetch all matching records (with reasonable limit), filter, then paginate
            # Note: Supabase has a default limit, so we fetch up to a large number for search
            # For very large datasets, consider implementing server-side search with pagination
            search_query = supabase.table("members").select("*").order("created_at", desc=True).limit(10000)  # Increased to fetch all members (current: ~1834)
            if final_location:
                # Include members with matching location_id OR NULL location_id
                search_query = search_query.or_(f"location_id.eq.{final_location},location_id.is.null")
            if status:
                search_query = search_query.eq("status", status)
            
            search_result = search_query.execute()
            all_members = search_result.data if search_result.data else []
            
            # Apply search filter
            search_lower = search.lower()
            filtered_members = [
                m for m in all_members
                if (
                    (m.get("first_name", "") or "").lower().find(search_lower) >= 0 or
                    (m.get("last_name", "") or "").lower().find(search_lower) >= 0 or
                    (m.get("full_name", "") or "").lower().find(search_lower) >= 0 or
                    (m.get("email", "") or "").lower().find(search_lower) >= 0 or
                    (str(m.get("phone", "") or "")).find(search) >= 0
                )
            ]
            total_count = len(filtered_members)
            
            # Apply pagination to filtered results
            members = filtered_members[offset:offset + limit]
        else:
            # No search: use efficient server-side pagination
            # First get the total count
            count_query = supabase.table("members").select("id", count="exact")
            if final_location:
                # Include members with matching location_id OR NULL location_id
                count_query = count_query.or_(f"location_id.eq.{final_location},location_id.is.null")
            if status:
                count_query = count_query.eq("status", status)
            
            count_result = count_query.execute()
            # Use the same pattern as other endpoints in the codebase
            if hasattr(count_result, 'count') and count_result.count is not None:
                total_count = count_result.count
            else:
                # Fallback: count the data array if count attribute is not available
                total_count = len(count_result.data or [])
            
            # Log for debugging
            logger.info(f"Members count query: total_count={total_count}, has_count_attr={hasattr(count_result, 'count')}, count_value={getattr(count_result, 'count', None)}")
            
            # Now get the paginated data
            query = supabase.table("members").select("*").order("created_at", desc=True)
            
            # Apply location filter - include members with matching location_id OR NULL location_id
            if final_location:
                # Use .or() to include both matching location_id and NULL location_id
                query = query.or_(f"location_id.eq.{final_location},location_id.is.null")
            
            # Apply status filter
            if status:
                query = query.eq("status", status)
            
            # Apply pagination using range
            query = query.range(offset, offset + limit - 1)
            
            result = query.execute()
            members = result.data if result.data else []
            
            # Log for debugging
            logger.info(f"Members pagination: page={page}, limit={limit}, total_count={total_count}, returned={len(members)}")
        
        # Calculate total pages
        total_pages = (total_count + limit - 1) // limit if total_count > 0 else 0
        
        # Return members with pagination metadata
        response_data = {
            "data": members,
            "pagination": {
                "page": page,
                "limit": limit,
                "total": total_count,
                "total_pages": total_pages
            }
        }
        
        logger.info(f"Returning members response: {len(members)} members, pagination: {response_data['pagination']}")
        return response_data
    except Exception as e:
        logger.error(f"Error listing members: {str(e)}", exc_info=True)
        # Return empty paginated response instead of crashing to prevent 500 error
        # Ensure page and limit are defined (they should be from function parameters)
        safe_page = page if 'page' in locals() else 1
        safe_limit = limit if 'limit' in locals() else 50
        return {"data": [], "pagination": {"page": safe_page, "limit": safe_limit, "total": 0, "total_pages": 0}}


@router.get("/count")
async def get_members_count(
    location_id: str = Query(None),
    user=Depends(get_current_user)
):
    """Get total count of members for generating sequential IDs"""
    import logging
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Use provided location_id or user's location
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("members").select("id", count="exact")
        
        if final_location:
            query = query.eq("location_id", final_location)
        
        result = query.execute()
        count = result.count if hasattr(result, 'count') else len(result.data or [])
        
        return {"count": count}
    except Exception as e:
        logger.error(f"Error getting members count: {str(e)}", exc_info=True)
        # Return 0 instead of crashing
        return {"count": 0}


@router.patch("/{member_id}")
async def update_member(member_id: str, payload: dict, user=Depends(get_current_user)):
    # Check location access (unless superadmin)
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    update_doc("members", member_id, payload)
    return {"ok": True}


@router.delete("/{member_id}")
async def delete_member(member_id: str, user=Depends(get_current_user)):
    # Check location access (unless superadmin)
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    delete_doc("members", member_id)
    return {"ok": True}


