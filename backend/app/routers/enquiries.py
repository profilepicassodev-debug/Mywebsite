from io import StringIO
import csv
from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from app.models.schemas import EnquiryCreate, EnquiryUpdate
from app.services.supabase import create_doc, list_docs, update_doc, delete_doc
from app.services.supabase_client import get_admin_client
from app.deps import get_current_user, get_location_filter
from fastapi import HTTPException


router = APIRouter(prefix="/enquiries", tags=["enquiries"])


def serialize_for_json(obj):
    """Recursively serialize objects for JSON (dates, datetimes, etc.)."""
    from datetime import date, datetime
    if isinstance(obj, (date, datetime)):
        return obj.isoformat()
    elif isinstance(obj, dict):
        return {k: serialize_for_json(v) for k, v in obj.items()}
    elif isinstance(obj, list):
        return [serialize_for_json(item) for item in obj]
    return obj


@router.post("")
async def create_enquiry(payload: EnquiryCreate, user=Depends(get_current_user)):
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        import json
        # Use model_dump_json to ensure all dates are serialized, then parse back
        # This is the most reliable way to handle date serialization
        json_str = payload.model_dump_json(exclude_none=True)
        data = json.loads(json_str)
        # Set location_id from user context if not provided
        if not data.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
            elif user.get("role") not in ("superadmin", "super_admin"):
                # Allow back_office and other roles to create enquiries, but warn if no location
                user_role = (user.get("role") or "").lower()
                if user_role not in ("back_office", "backoffice"):
                    raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        # Track which front desk user created this enquiry
        user_id = user.get("userId") or user.get("id")
        if user_id:
            data["created_by"] = user_id
        data["status"] = "new"
        # Set first contact deadline (24 hours from now)
        from datetime import datetime, timedelta
        data["first_contact_deadline"] = (datetime.utcnow() + timedelta(hours=24)).isoformat()
        # Don't set created_at - let database default handle it
        
        # Final pass to ensure all dates are serialized before sending to Supabase
        data = serialize_for_json(data)
        
        # Force complete JSON serialization/deserialization to ensure everything is clean
        try:
            # This will raise if anything is not JSON serializable
            json_str = json.dumps(data)
            # Parse back to ensure we have clean data (all dates become strings)
            data = json.loads(json_str)
        except TypeError as e:
            logger.error(f"Data contains non-serializable objects: {e}")
            logger.error(f"Data types: {[(k, type(v).__name__) for k, v in data.items()]}")
            # Try to find which field is causing the issue
            for key, value in data.items():
                try:
                    json.dumps(value)
                except TypeError:
                    logger.error(f"Non-serializable field found: {key} = {value} (type: {type(value)})")
            raise HTTPException(status_code=500, detail=f"Data serialization error: {str(e)}")
        
        logger.info(f"Creating enquiry with data keys: {list(data.keys())}")
        logger.info(f"Creating enquiry with location_id: {data.get('location_id')}, status: {data.get('status')}, name: {data.get('name')}")
        
        # Try to create enquiry, with fallback if first_contact_deadline column doesn't exist
        try:
            eid = create_doc("enquiries", data)
            logger.info(f"Enquiry created successfully with ID: {eid}")
        except Exception as create_error:
            error_msg = str(create_error)
            # Check if it's a PostgREST schema cache error for first_contact_deadline
            if "PGRST204" in error_msg and "first_contact_deadline" in error_msg:
                logger.warning(f"first_contact_deadline column not found in schema cache. Attempting without it: {error_msg}")
                # Remove first_contact_deadline and try again
                data_without_deadline = {k: v for k, v in data.items() if k != "first_contact_deadline"}
                try:
                    eid = create_doc("enquiries", data_without_deadline)
                    logger.info(f"Enquiry created successfully without first_contact_deadline with ID: {eid}")
                    logger.warning("Please run the database migration to add the first_contact_deadline column. See backend/supabase_schema.sql")
                except Exception as retry_error:
                    logger.error(f"Failed to create enquiry even without first_contact_deadline: {str(retry_error)}")
                    raise HTTPException(
                        status_code=500, 
                        detail=f"Failed to create enquiry. Database schema may be missing columns. Please run migrations: {str(retry_error)}"
                    )
            else:
                # Re-raise if it's a different error
                raise
        
        # Auto-create follow-up with 24-hour deadline
        try:
            from datetime import datetime, timedelta
            from app.services.supabase import create_doc as create_followup_doc
            
            # Calculate deadline (24 hours from now)
            deadline_date = (datetime.utcnow() + timedelta(hours=24)).date().isoformat()
            
            followup_data = {
                "enquiry_id": eid,
                "followup_type": "enquiry_call",
                "notes": f"Auto-created follow-up for enquiry {eid}. Call within 24 hours.",
                "status": "pending",
                "deadline_date": deadline_date,
                "deadline_reason": "Initial enquiry follow-up - call within 24 hours",
                "auto_created": True,
                "location_id": data.get("location_id"),
                "created_by": user_id
            }
            
            followup_id = create_followup_doc("followups", followup_data)
            logger.info(f"Auto-created follow-up {followup_id} for enquiry {eid} with deadline {deadline_date}")
        except Exception as followup_error:
            # Don't fail enquiry creation if follow-up creation fails
            logger.warning(f"Failed to create auto-follow-up for enquiry {eid}: {str(followup_error)}")
        
        # Create notifications for creator, admin, and superadmin (not other individuals)
        try:
            from app.services.notification_helper import create_notifications_for_creator_and_admins
            enquiry_name = data.get('name') or data.get('first_name', 'New Enquiry')
            enquiry_type = data.get('enquiry_type', 'enquiry')
            enquiry_location_id = data.get('location_id')
            
            # Determine action URL based on user role
            action_url = None
            if user.get("role") in ["admin", "superadmin", "super_admin"]:
                action_url = f"/admin/enquiries"
            elif user.get("role") == "front_desk":
                action_url = f"/front-desk/enquiries"
            elif user.get("role") in ["back_office", "backoffice"]:
                action_url = f"/back-office/enquiries"
            
            create_notifications_for_creator_and_admins(
                creator_id=user_id,
                title="New Enquiry Created",
                body=f"New {enquiry_type} enquiry from {enquiry_name}",
                notification_type="info",
                location_id=enquiry_location_id,
                action_url=action_url,
                related_entity_type="enquiry",
                related_entity_id=eid
            )
            logger.info(f"Notifications created for new enquiry: {eid}")
        except Exception as notif_error:
            # Don't fail enquiry creation if notification fails
            logger.warning(f"Failed to create notification for enquiry {eid}: {str(notif_error)}")
        
        # Send thank you email to enquiry submitter if email is available (background task, don't block)
        enquiry_email = data.get('email')
        if enquiry_email:
            try:
                from app.services.notifications import send_email
                from app.services.email_templates import get_enquiry_thank_you_email_template
                
                enquiry_name = data.get('name') or f"{data.get('first_name', '')} {data.get('surname', '')}".strip() or 'Valued Visitor'
                
                # Get professional HTML email template with enhanced details
                email_subject, email_html = get_enquiry_thank_you_email_template(
                    enquiry_name=enquiry_name,
                    enquiry_type=data.get('enquiry_type'),
                    membership_type_interested=data.get('membership_type_interested'),
                    contact_phone=data.get('phone') or data.get('mobile')
                )
                
                # Plain text fallback
                email_body = f"""
Dear {enquiry_name},

Thank you for visiting TheXL Gym and taking the time to submit your enquiry!

We're excited that you're interested in joining our fitness community. Our team has received your enquiry and will get back to you soon with more information about our membership plans, facilities, and services.

We're here to help you achieve your fitness goals and look forward to welcoming you to TheXL Gym family.

If you have any immediate questions, please feel free to contact us at thexlgym@gmail.com.

Best regards,
TheXL Gym Team
                """
                
                # Send thank you email with HTML template
                await send_email(
                    to=enquiry_email,
                    subject=email_subject,
                    body=email_body.strip(),
                    html=email_html
                )
                logger.info(f"Thank you email sent to {enquiry_email} for enquiry {eid}")
            except Exception as email_error:
                # Don't fail enquiry creation if email fails
                logger.warning(f"Failed to send thank you email for enquiry {eid}: {str(email_error)}")
        
        # If it's a phone enquiry, create phone enquiry transfer tracking
        if data.get("enquiry_type") == "phone":
            from app.services.supabase_client import get_client
            from datetime import datetime
            from app.services.automation_service import get_current_shift
            
            supabase = get_client()
            current_shift = get_current_shift()
            
            transfer_data = {
                "enquiry_id": eid,
                "received_by": user_id,
                "received_shift": current_shift,
                "received_at": datetime.utcnow().isoformat(),
                "status": "pending"
            }
            supabase.table("phone_enquiry_transfers").insert(transfer_data).execute()
        
        return {"id": eid}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating enquiry: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to create enquiry: {str(e)}")


@router.get("")
async def list_enquiries(
    status: str | None = None, 
    counselor_id: str | None = None,
    type: str | None = None,  # enquiry_type filter
    search: str | None = None,  # Search by name, email, phone
    location_id: str | None = None,  # Location filter
    limit: int = 500, 
    user=Depends(get_current_user)
):
    """List enquiries with filters. Superadmin sees all, others see only their location."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        where = []
        
        # Filter by status
        if status:
            where.append(("status", "==", status))
        
        # Filter by counselor (map assigned_counselor_id to assigned_to)
        if counselor_id:
            where.append(("assigned_to", "==", counselor_id))
        
        # Filter by enquiry type
        if type:
            where.append(("enquiry_type", "==", type))
        
        # Apply location filter (unless superadmin)
        location_filter = get_location_filter(user)
        logger.info(f"Listing enquiries - user role: {user.get('role')}, location_filter: {location_filter}, location_id param: {location_id}, status filter: {status}")
        if location_filter:
            where.append(("location_id", "==", location_filter))
        elif location_id:
            # Allow explicit location_id for superadmin
            where.append(("location_id", "==", location_id))
        
        logger.info(f"Query filters (where clauses): {where}")
        # Get enquiries with optimized query - order by created_at DESC for latest first
        # Use list_docs with ordering for better performance
        from app.services.supabase_client import get_client
        supabase = get_client()
        
        # Build query with proper ordering and indexing
        query = supabase.table("enquiries").select("*").order("created_at", desc=True).limit(limit)
        
        # Apply filters
        if where:
            for field, op, value in where:
                if op == "==":
                    query = query.eq(field, value)
        
        result = query.execute()
        enquiries = result.data if result.data else []
        logger.info(f"Found {len(enquiries)} enquiries before search filter")
        
        # Ensure enquiries is a list
        if not isinstance(enquiries, list):
            enquiries = []
        
        # Apply search filter (client-side filtering for text search)
        if search:
            search_lower = search.lower()
            enquiries = [
                e for e in enquiries
                if search_lower in (e.get("name") or "").lower()
                or search_lower in (e.get("email") or "").lower()
                or search_lower in (e.get("phone") or "").lower()
                or search_lower in (e.get("interest") or "").lower()
            ]
        
        logger.info(f"Returning {len(enquiries)} enquiries")
        return enquiries
    except Exception as e:
        logger.error(f"Error fetching enquiries: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch enquiries: {str(e)}")


@router.get("/{enquiry_id}")
async def get_enquiry(enquiry_id: str, user=Depends(get_current_user)):
    """Get a single enquiry by ID"""
    import logging
    from app.services.supabase import get_doc
    
    logger = logging.getLogger(__name__)
    
    try:
        enquiry = get_doc("enquiries", enquiry_id)
        if not enquiry:
            raise HTTPException(status_code=404, detail="Enquiry not found")
        
        # Check location access (unless superadmin or back_office)
        user_role = (user.get("role") or "").lower()
        location_filter = get_location_filter(user)
        # Allow back_office to access enquiries without strict location requirements
        if user_role not in ("superadmin", "super_admin", "back_office", "backoffice"):
            if location_filter and enquiry.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied to this enquiry")
        
        # Serialize dates for JSON response
        enquiry = serialize_for_json(enquiry)
        
        return enquiry
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching enquiry {enquiry_id}: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch enquiry: {str(e)}")


@router.patch("/{enquiry_id}")
async def update_enquiry(enquiry_id: str, payload: EnquiryUpdate, user=Depends(get_current_user)):
    """Update an enquiry with robust data cleaning and error handling"""
    import logging
    import json
    from datetime import datetime
    from app.services.supabase import get_doc
    
    logger = logging.getLogger(__name__)
    
    try:
        # Check if enquiry exists and user has access
        enquiry = get_doc("enquiries", enquiry_id)
        if not enquiry:
            raise HTTPException(status_code=404, detail="Enquiry not found")
        
        # Check location access (unless superadmin or back_office)
        user_role = (user.get("role") or "").lower()
        location_filter = get_location_filter(user)
        # Allow back_office to access enquiries without strict location requirements
        if user_role not in ("superadmin", "super_admin", "back_office", "backoffice"):
            if location_filter and enquiry.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied to this enquiry")
        
        # Convert Pydantic model to dict and serialize dates
        update_data = payload.model_dump(exclude_none=True)
        
        # Serialize dates and other non-JSON-serializable objects
        update_data = serialize_for_json(update_data)
        
        # Force JSON serialization/deserialization to ensure everything is clean
        try:
            json_str = json.dumps(update_data)
            update_data = json.loads(json_str)
        except TypeError as e:
            logger.error(f"Data contains non-serializable objects: {e}")
            raise HTTPException(status_code=500, detail=f"Data serialization error: {str(e)}")
        
        # List of valid database columns (based on schema)
        # Note: assigned_counselor_id is mapped to assigned_to in the update handler
        valid_columns = {
            "id", "name", "email", "phone", "source", "interest", "status", "assigned_to",
            "created_by", "location_id", "notes", "follow_up_date",
            "converted_to_member_id", "converted_at", "form_data", "enquiry_type",
            "preferred_call_time", "assigned_counsellor", "created_at", "updated_at",
            # Follow-up fields
            "callback_date", "callback_time", "followup_history", "last_followup_at",
            "next_followup_date", "completed_at", "priority",
            "followup_notification_sent", "followup_overdue_warning_sent",
            "updated_by", "transfer_history",
            # Extended form fields
            "first_name", "middle_name", "surname", "address", "pin_code", "date_of_birth",
            "occupation", "gender", "marital_status", "height", "weight", "bmi",
            "workout_frequency", "months_not_worked_out", "current_member_status",
            "current_club_name", "fitness_goals", "other_fitness_goal", "enquiry_source",
            "telemarketing_details", "referred_by_member", "referred_by_staff",
            "other_source_details", "medications", "ailments", "par_q_responses",
            "exercised_before", "purpose_of_joining", "health_history", "vaccination_first",
            "vaccination_second", "vaccination_booster", "habits", "other_medical_conditions",
            "services_interested", "consent_given", "attendant_name", "member_signature", "membership_type_interested"
        }
        
        # Clean payload - remove None, empty string, or undefined values
        cleaned_payload = {}
        for key, value in update_data.items():
            # Map assigned_counselor_id to assigned_to (schema uses assigned_to)
            if key == "assigned_counselor_id":
                key = "assigned_to"
            
            # Skip invalid columns
            if key not in valid_columns:
                logger.warning(f"Skipping invalid column: {key}")
                continue
            
            # Skip None, empty strings, and "undefined"
            if value is None or value == "" or value == "undefined":
                continue
            
            # Handle date fields - convert to proper format if needed
            if key in ["date_of_birth", "follow_up_date", "callback_date", "next_followup_date"] and isinstance(value, str):
                try:
                    # If it's just a date (YYYY-MM-DD), keep it as is
                    if len(value.strip()) == 10 and value.count("-") == 2:
                        cleaned_payload[key] = value.strip()
                    # If it's a datetime string, extract just the date part
                    elif "T" in value:
                        cleaned_payload[key] = value.split("T")[0]
                    else:
                        cleaned_payload[key] = value.strip()
                except Exception as e:
                    logger.warning(f"Error parsing date field {key}: {e}")
                    continue
            
            # Handle timestamp fields - ensure proper ISO format
            elif key in ["completed_at", "last_followup_at", "converted_at", "created_at", "updated_at"] and isinstance(value, str):
                try:
                    # If it's already an ISO string, use it as is
                    if "T" in value or value.endswith("+00:00") or value.endswith("Z"):
                        # Ensure it has timezone info
                        if not value.endswith("+00:00") and not value.endswith("Z"):
                            cleaned_payload[key] = value + "+00:00"
                        else:
                            cleaned_payload[key] = value
                    else:
                        # Try to parse and reformat
                        from datetime import datetime
                        dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
                        cleaned_payload[key] = dt.isoformat() + "+00:00"
                except Exception as e:
                    logger.warning(f"Error parsing timestamp field {key}: {e}")
                    # If parsing fails, try to use as-is if it looks like a valid timestamp
                    if "T" in value:
                        cleaned_payload[key] = value
                    else:
                        continue
            
            # Handle numeric fields
            elif key in ["height", "weight", "bmi", "months_not_worked_out"]:
                try:
                    if isinstance(value, str):
                        # Try to convert to float
                        cleaned_payload[key] = float(value) if value.strip() else None
                    else:
                        cleaned_payload[key] = value
                except (ValueError, AttributeError):
                    logger.warning(f"Invalid numeric value for {key}: {value}")
                    continue
            
            # Handle boolean fields
            elif key in ["exercised_before", "consent_given", "vaccination_first", 
                         "vaccination_second", "vaccination_booster", "followup_notification_sent",
                         "followup_overdue_warning_sent"]:
                if isinstance(value, bool):
                    cleaned_payload[key] = value
                elif isinstance(value, str):
                    cleaned_payload[key] = value.lower() in ("true", "1", "yes", "on")
                else:
                    cleaned_payload[key] = bool(value)
            
            # Handle JSON/object fields
            elif key in ["form_data", "fitness_goals", "enquiry_source", "par_q_responses", 
                        "health_history", "services_interested", "followup_history"]:
                if isinstance(value, (dict, list)):
                    cleaned_payload[key] = value
                elif isinstance(value, str):
                    try:
                        # Try to parse as JSON
                        cleaned_payload[key] = json.loads(value)
                    except json.JSONDecodeError:
                        # If it's not valid JSON, skip it
                        logger.warning(f"Invalid JSON for {key}: {value}")
                        continue
            
            # For all other fields, include if they have valid values
            else:
                if isinstance(value, str):
                    value_stripped = value.strip()
                    if value_stripped:
                        cleaned_payload[key] = value_stripped
                else:
                    cleaned_payload[key] = value
        
        # Add update metadata
        cleaned_payload["updated_at"] = datetime.utcnow().isoformat() + "+00:00"
        user_id = user.get("userId") or user.get("id")
        if user_id:
            cleaned_payload["updated_by"] = user_id
        
        # Remove fields that shouldn't be updated
        cleaned_payload.pop("id", None)
        cleaned_payload.pop("created_at", None)
        cleaned_payload.pop("created_by", None)  # Don't allow changing who created it
        
        logger.info(f"Updating enquiry {enquiry_id} with {len(cleaned_payload)} fields")
        logger.debug(f"Update payload keys: {list(cleaned_payload.keys())}")
        
        # Attempt update with retry logic for schema cache errors
        try:
            update_doc("enquiries", enquiry_id, cleaned_payload)
            logger.info(f"Enquiry {enquiry_id} updated successfully")
        except Exception as db_error:
            error_str = str(db_error)
            logger.error(f"Database error updating enquiry {enquiry_id}: {error_str}")
            
            # Handle PGRST204 schema cache errors
            if "PGRST204" in error_str or "schema cache" in error_str.lower():
                # Extract the problematic column from error message
                problematic_field = None
                if "column" in error_str.lower():
                    # Try to extract column name from error
                    import re
                    match = re.search(r"column\s+['\"]?(\w+)['\"]?", error_str, re.IGNORECASE)
                    if match:
                        problematic_field = match.group(1)
                
                if problematic_field and problematic_field in cleaned_payload:
                    logger.warning(f"Removing problematic field {problematic_field} and retrying")
                    cleaned_payload.pop(problematic_field, None)
                    try:
                        update_doc("enquiries", enquiry_id, cleaned_payload)
                        logger.info(f"Enquiry {enquiry_id} updated successfully after removing {problematic_field}")
                    except Exception as retry_error:
                        logger.error(f"Retry failed: {str(retry_error)}")
                        raise HTTPException(
                            status_code=500,
                            detail=f"Failed to update enquiry after retry: {str(retry_error)}"
                        )
                else:
                    raise HTTPException(
                        status_code=500,
                        detail=f"Database schema error. Please ensure all fields exist in the database schema."
                    )
            else:
                # Re-raise other database errors
                raise
        
        # If status is updated to "visited" or "converted", trigger shift transfer check
        if cleaned_payload.get("status") in ["visited", "converted"]:
            from app.services.supabase_client import get_client
            from app.services.automation_service import transfer_phone_enquiry_to_shift
            
            supabase = get_client()
            
            # Check if this is a phone enquiry
            enquiry_result = supabase.table("enquiries").select("enquiry_type, created_at").eq("id", enquiry_id).execute()
            if enquiry_result.data and enquiry_result.data[0].get("enquiry_type") == "phone":
                visited_at = datetime.utcnow()
                await transfer_phone_enquiry_to_shift(enquiry_id, visited_at)
        
        return {"ok": True, "message": "Enquiry updated successfully"}
    
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating enquiry {enquiry_id}: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to update enquiry: {str(e)}")


@router.post("/{enquiry_id}/mark_visited")
async def mark_enquiry_visited(enquiry_id: str, user=Depends(get_current_user)):
    """Mark enquiry as visited and trigger shift transfer if needed"""
    from app.services.supabase_client import get_client
    from datetime import datetime
    from app.services.automation_service import transfer_phone_enquiry_to_shift
    
    supabase = get_client()
    
    # Update enquiry status
    supabase.table("enquiries").update({
        "status": "visited",
        "updated_at": datetime.utcnow().isoformat()
    }).eq("id", enquiry_id).execute()
    
    # Check if this is a phone enquiry and trigger transfer
    enquiry_result = supabase.table("enquiries").select("enquiry_type").eq("id", enquiry_id).execute()
    if enquiry_result.data and enquiry_result.data[0].get("enquiry_type") == "phone":
        visited_at = datetime.utcnow()
        transfer_result = await transfer_phone_enquiry_to_shift(enquiry_id, visited_at)
        return {
            "ok": True,
            "message": "Enquiry marked as visited",
            "transfer": transfer_result
        }
    
    return {"ok": True, "message": "Enquiry marked as visited"}


@router.delete("/{enquiry_id}")
async def delete_enquiry(enquiry_id: str, user=Depends(get_current_user)):
    """Delete an enquiry and all related records"""
    import logging
    from app.services.supabase import get_doc
    
    logger = logging.getLogger(__name__)
    
    try:
        # Check if enquiry exists and user has access
        enquiry = get_doc("enquiries", enquiry_id)
        if not enquiry:
            raise HTTPException(status_code=404, detail="Enquiry not found")
        
        # Check location access (unless superadmin or back_office)
        user_role = (user.get("role") or "").lower()
        location_filter = get_location_filter(user)
        # Allow back_office to access enquiries without strict location requirements
        if user_role not in ("superadmin", "super_admin", "back_office", "backoffice"):
            if location_filter and enquiry.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied to this enquiry")
        
        # Delete related records first to avoid foreign key constraint violations
        # Use admin client to bypass RLS and ensure we can delete all related records
        supabase = get_admin_client()
        
        # List of tables that reference enquiries
        related_tables = [
            "enquiry_calls",
            "call_assignments", 
            "phone_enquiry_transfers"
        ]
        
        # Delete from all related tables
        for table_name in related_tables:
            try:
                result = supabase.table(table_name).delete().eq("enquiry_id", enquiry_id).execute()
                deleted_count = len(result.data) if result.data else 0
                if deleted_count > 0:
                    logger.info(f"Deleted {deleted_count} records from {table_name} for enquiry {enquiry_id}")
            except Exception as e:
                error_msg = str(e)
                # If table doesn't exist or column doesn't exist, that's okay
                if "does not exist" in error_msg.lower() or "column" in error_msg.lower():
                    logger.debug(f"Table {table_name} or column enquiry_id may not exist: {error_msg}")
                else:
                    logger.warning(f"Error deleting from {table_name} for enquiry {enquiry_id}: {error_msg}")
                # Continue with deletion even if this fails
        
        # Now delete the enquiry itself
        delete_doc("enquiries", enquiry_id)
        logger.info(f"Enquiry {enquiry_id} deleted successfully by user {user.get('userId') or user.get('id')}")
        return {"ok": True, "message": "Enquiry deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        error_str = str(e)
        # Check if it's a foreign key constraint error
        if "23503" in error_str or "foreign key" in error_str.lower():
            logger.error(f"Foreign key constraint error deleting enquiry {enquiry_id}: {error_str}")
            raise HTTPException(
                status_code=500, 
                detail="Failed to delete enquiry due to related records. Please ensure the database schema migration has been applied to enable cascade deletion."
            )
        logger.error(f"Error deleting enquiry {enquiry_id}: {error_str}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to delete enquiry: {error_str}")


@router.get("/export.csv")
async def export_enquiries_csv(status: str | None = None, user=Depends(get_current_user)):
    rows = list_enquiries.__wrapped__(status=status, counselor_id=None, limit=2000, user=user)  # type: ignore
    rows = rows if isinstance(rows, list) else []
    if not rows:
        rows = []
    headers = [
        "id",
        "name",
        "phone",
        "email",
        "interest",
        "source",
        "status",
        "assigned_counselor_id",
    ]
    buffer = StringIO()
    writer = csv.DictWriter(buffer, fieldnames=headers)
    writer.writeheader()
    for r in rows:
        writer.writerow({k: r.get(k, "") for k in headers})
    buffer.seek(0)
    return StreamingResponse(buffer, media_type="text/csv", headers={"Content-Disposition": "attachment; filename=enquiries.csv"})


@router.post("/auto-reassign-overdue")
async def auto_reassign_overdue_enquiries(user=Depends(get_current_user)):
    """
    Auto-reassign enquiries that haven't had first contact within 24 hours
    to another front office staff member in the same location
    """
    import logging
    from datetime import datetime, timedelta
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        now = datetime.utcnow()
        cutoff_time = (now - timedelta(hours=24)).isoformat()
        
        # Get all enquiries without first contact that are past deadline
        try:
            enquiries_response = supabase.table("enquiries")\
                .select("id, location_id, assigned_to, first_contact_deadline, first_contact_made_at, status")\
                .is_("first_contact_made_at", "null")\
                .lte("first_contact_deadline", now.isoformat())\
                .eq("status", "new")\
                .execute()
        except Exception as query_error:
            logger.error(f"Error querying enquiries: {str(query_error)}")
            # If column doesn't exist, return success with 0 count
            return {"reassigned_count": 0, "message": "Feature not available - schema update required"}
        
        if not enquiries_response.data:
            return {"reassigned_count": 0, "message": "No overdue enquiries to reassign"}
        
        enquiries = enquiries_response.data
        reassigned_count = 0
        
        for enquiry in enquiries:
            try:
                location_id = enquiry.get("location_id")
                current_assigned_to = enquiry.get("assigned_to")
                
                if not location_id:
                    logger.warning(f"Enquiry {enquiry['id']} has no location_id, skipping")
                    continue
                
                # Get all front desk staff in the same location (only front_desk, not back_office)
                staff_response = supabase.table("users")\
                    .select("id, name, email")\
                    .eq("location_id", location_id)\
                    .eq("role", "front_desk")\
                    .eq("is_active", True)\
                    .execute()
                
                if not staff_response.data:
                    logger.warning(f"No front desk staff found for location {location_id}")
                    continue
                
                # Filter out current assignee if exists
                available_staff = [
                    s for s in staff_response.data 
                    if s.get("id") != current_assigned_to
                ]
                
                if not available_staff:
                    # If no other staff, cycle back to first available
                    available_staff = staff_response.data
                
                # Assign to first available staff (or round-robin based on current assignment)
                import random
                new_assigned_to = random.choice(available_staff)["id"]
                
                # Update enquiry - use assigned_to field (which is mapped from assigned_counselor_id in frontend)
                update_response = supabase.table("enquiries")\
                    .update({
                        "assigned_to": new_assigned_to,
                        "updated_at": now.isoformat(),
                        "updated_by": user.get("userId") or user.get("id")
                    })\
                    .eq("id", enquiry["id"])\
                    .execute()
                
                # Also create a notification for the newly assigned staff member
                try:
                    from app.services.notification_helper import create_notification_for_user
                    create_notification_for_user(
                        user_id=new_assigned_to,
                        title="New Enquiry Assigned",
                        body=f"An enquiry has been automatically assigned to you (transferred after 24 hours without contact).",
                        notification_type="info",
                        action_url=f"/front-desk/enquiries?enquiry={enquiry['id']}",
                        related_entity_type="enquiry",
                        related_entity_id=enquiry["id"],
                        location_id=location_id
                    )
                    logger.info(f"Notification sent to {new_assigned_to} for reassigned enquiry {enquiry['id']}")
                except Exception as notif_error:
                    logger.warning(f"Failed to send notification for reassigned enquiry: {str(notif_error)}")
                
                if update_response.data:
                    reassigned_count += 1
                    logger.info(f"Reassigned enquiry {enquiry['id']} to {new_assigned_to}")
            except Exception as enquiry_error:
                logger.error(f"Error processing enquiry {enquiry.get('id', 'unknown')}: {str(enquiry_error)}")
                continue
        
        return {
            "reassigned_count": reassigned_count,
            "message": f"Successfully reassigned {reassigned_count} overdue enquiry(ies)"
        }
    
    except Exception as e:
        logger.error(f"Error auto-reassigning overdue enquiries: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to auto-reassign: {str(e)}")

