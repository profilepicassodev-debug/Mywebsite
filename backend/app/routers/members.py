from fastapi import APIRouter, Depends, HTTPException, Query, BackgroundTasks
from datetime import datetime
from collections import defaultdict
import logging
from app.models.schemas import MemberCreate, Member
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter

logger = logging.getLogger(__name__)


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
        'status', 'sr_no', 'membership_id', 'emergency_contact', 'emergency_phone',
        # 5-year fitness journey (paper form)
        'fitness_journey_5_year', 'fitness_journey_includes', 'fitness_journey_excludes'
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
        # 5-year fitness journey (frontend -> db)
        'fitnessJourney5Year': 'fitness_journey_5_year',
        'fitness_journey_5_year': 'fitness_journey_5_year',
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
        'fitnessGoals', 'workoutFrequency', 'workoutExperience',
        # 5-year fitness journey (keep in documents too for backward compatibility)
        'fitness_journey_includes', 'fitness_journey_excludes', 'fitnessJourneyIncludes', 'fitnessJourneyExcludes'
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


@router.get("/{member_id}/activity_summary")
async def get_member_activity_summary(member_id: str, user=Depends(get_current_user)):
    """
    Consolidated member journey summary for dashboards/registration view.

    Includes:
    - Basic member info + membership dates/status
    - Renewal count & payments summary
    - Membership expiry status
    - PT sessions booked
    - Swimming sessions booked (via bookings.service_type = 'swimming')
    - BC reports (bookings/counselling) and last BC date
    - Membership freezes
    - Attendance totals and month-wise stats
    """
    from app.services.supabase_client import get_client

    supabase = get_client()

    # 1) Load member and validate
    member = supabase.table("members").select("*").eq("id", member_id).limit(1).execute()
    if not member.data:
        raise HTTPException(status_code=404, detail="Member not found")
    member_data = member.data[0]

    location_filter = get_location_filter(user)
    if location_filter and member_data.get("location_id") not in (None, location_filter):
        # Optional: enforce same-location access
        raise HTTPException(status_code=403, detail="Not allowed to view this member")

    # 2) Payments & renewals
    payments_query = supabase.table("payments").select("id, amount, payment_type, payment_date, status").eq("member_id", member_id)
    if location_filter:
        payments_query = payments_query.eq("location_id", location_filter)
    payments_result = payments_query.execute()
    payments = payments_result.data or []

    renewals_count = len([p for p in payments if (p.get("payment_type") or "").lower() == "renewal"])
    total_payments_count = len(payments)
    total_amount_paid = float(sum(float(p.get("amount") or 0) for p in payments))

    # 3) Membership expiry status
    membership_end = member_data.get("end_date") or member_data.get("membership_end")
    membership_status = member_data.get("membership_status") or member_data.get("status") or "active"

    # 4) PT sessions booked
    pt_sessions = list_docs("pt_sessions", limit=5000, where=[("member_id", "==", member_id)])
    pt_sessions_count = len(pt_sessions or [])

    # 5) Swimming sessions via bookings (service_type = 'swimming')
    swim_query = supabase.table("bookings").select("id, booking_date, service_type").eq("member_id", member_id)
    if location_filter:
        swim_query = swim_query.eq("location_id", location_filter)
    swim_result = swim_query.execute()
    swim_bookings = [b for b in (swim_result.data or []) if (b.get("service_type") or "").lower() == "swimming"]
    swimming_sessions_count = len(swim_bookings)

    # 6) BC reports: include both bc_counselling and InBody measurements
    bc_query = supabase.table("bc_counselling").select("id, counselling_date, created_at, status").eq("member_id", member_id)
    if location_filter:
        bc_query = bc_query.eq("location_id", location_filter)
    bc_result = bc_query.execute()
    bc_records = bc_result.data or []
    
    # Also get InBody measurements for this member
    # First get member's location_id to filter measurements
    member_location_id = member_data.get("location_id")
    inbody_query = supabase.table("inbody_measurements").select("id, measurement_date, created_at, member_id").eq("member_id", member_id)
    
    # Filter by location if needed (member's location must match user's location filter)
    if location_filter and member_location_id != location_filter:
        # Member is not in user's location, so no InBody measurements should be returned
        inbody_measurements = []
    else:
        try:
            inbody_result = inbody_query.execute()
            inbody_measurements = inbody_result.data or []
        except Exception as e:
            logger.warning(f"Error fetching InBody measurements: {str(e)}")
            inbody_measurements = []
    
    # Combine BC counselling and InBody measurements
    all_bc_records = bc_records.copy()
    for im in inbody_measurements:
        all_bc_records.append({
            "id": im.get("id"),
            "counselling_date": im.get("measurement_date"),
            "created_at": im.get("created_at") or im.get("measurement_date"),
            "status": "completed"
        })
    
    last_bc_date = None
    if all_bc_records:
        # Prefer counselling_date/measurement_date, fall back to created_at
        def bc_key(r):
            return r.get("counselling_date") or r.get("created_at") or ""
        last_bc = max(all_bc_records, key=bc_key)
        last_bc_date = last_bc.get("counselling_date") or last_bc.get("created_at")

    # 7) Membership freezes
    freeze_query = supabase.table("freezes").select("id, start_date, end_date, status").eq("member_id", member_id)
    if location_filter:
        freeze_query = freeze_query.eq("location_id", location_filter)
    freeze_result = freeze_query.execute()
    freezes = freeze_result.data or []
    active_freezes = [f for f in freezes if (f.get("status") or "").lower() in ("approved", "active")]

    # 8) Attendance totals + month-wise stats
    attendance_query = supabase.table("attendance").select("id, check_in, status").eq("member_id", member_id)
    if location_filter:
        attendance_query = attendance_query.eq("location_id", location_filter)
    attendance_result = attendance_query.execute()
    attendance_rows = attendance_result.data or []

    total_attendance = len(attendance_rows)
    # Month-wise counts keyed by "YYYY-MM"
    monthly_attendance: dict[str, int] = defaultdict(int)
    for row in attendance_rows:
        check_in = row.get("check_in")
        if not check_in:
            continue
        try:
            # check_in is ISO timestamp string
            month_key = check_in[:7]  # 'YYYY-MM'
            monthly_attendance[month_key] += 1
        except Exception:
            continue

    # Build response
    return {
        "member": {
            "id": member_data.get("id"),
            "name": f"{member_data.get('first_name', '')} {member_data.get('last_name', '')}".strip() or member_data.get("full_name"),
            "membership_plan": member_data.get("membership_plan"),
            "membership_status": membership_status,
            "membership_start": member_data.get("start_date") or member_data.get("membership_start"),
            "membership_end": membership_end,
        },
        "payments": {
            "total_count": total_payments_count,
            "total_amount": total_amount_paid,
            "renewals_count": renewals_count,
        },
        "pt_sessions": {
            "count": pt_sessions_count,
        },
        "swimming_sessions": {
            "count": swimming_sessions_count,
        },
        "bc_reports": {
            "count": len(all_bc_records),  # Includes both BC counselling and InBody measurements
            "last_bc_date": last_bc_date,
            "bc_counselling_count": len(bc_records),
            "inbody_measurements_count": len(inbody_measurements),
        },
        "freezes": {
            "total": len(freezes),
            "active": len(active_freezes),
        },
        "attendance": {
            "total": total_attendance,
            "monthly": monthly_attendance,
        },
    }

@router.post("", response_model=dict)
async def create_member(payload: dict, background_tasks: BackgroundTasks, user=Depends(get_current_user)):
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
                # create_doc and list_docs are already imported at the top
                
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
                        "use_default_password": True,  # Flag to track if using default password
                        "created_at": datetime.utcnow().isoformat(),
                        "updated_at": datetime.utcnow().isoformat()
                    }
                    
                    user_id = create_doc("users", user_data)
                    logger.info(f"Auto-created user account for member {new_id}: {member_email} (User ID: {user_id})")
                    
                    # Send welcome email with credentials (in background)
                    try:
                        from app.services.email_service import send_email
                        from app.services.email_templates import get_user_credentials_email_template
                        
                        subject, html_content = get_user_credentials_email_template(
                            user_name=member_name,
                            email=member_email,
                            password=default_password,  # Send default password
                            role="member"
                        )
                        
                        # Create plain text body from HTML (simple extraction)
                        import re
                        text_body = re.sub(r'<[^>]+>', '', html_content).strip()
                        text_body = text_body.replace('&nbsp;', ' ').replace('&amp;', '&').replace('&lt;', '<').replace('&gt;', '>')
                        
                        # Add email sending to background tasks (async function)
                        background_tasks.add_task(
                            send_email,
                            to=member_email,
                            subject=subject,
                            body=text_body,  # Required parameter
                            html=html_content
                        )
                        logger.info(f"Welcome email with credentials queued for {member_email}")
                    except Exception as email_error:
                        # Don't fail user creation if email fails
                        logger.warning(f"Failed to queue welcome email to {member_email}: {str(email_error)}")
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
                    member_id=new_id,
                    action_url="/admin/members",
                    related_entity_type="member",
                    related_entity_id=new_id
                )
            else:
                # Fallback: create a general notification if no location
                from app.services.notification_helper import create_notification
                create_notification(
                    title="New Member Registered",
                    body=f"{member_name} has been registered successfully",
                    notification_type="success",
                    member_id=new_id,
                    action_url="/admin/members",
                    related_entity_type="member",
                    related_entity_id=new_id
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
        
        # Create payment record and send payment receipt email if fees are paid
        try:
            registration_data = payload.get('registration_form_data') or payload.get('additional_details') or {}
            fees_data = registration_data.get('fees') if isinstance(registration_data, dict) else {}
            if not fees_data:
                # Try to get from additional_details
                additional_details = payload.get('additional_details', {})
                fees_data = additional_details.get('fees', {})
            
            fees_amount = fees_data.get('amount') if isinstance(fees_data, dict) else None
            fees_paid_date = fees_data.get('paid_date') if isinstance(fees_data, dict) else None
            receipt_number = registration_data.get('receiptNumber') if isinstance(registration_data, dict) else None
            if not receipt_number:
                # Try from additional_details
                course_data = additional_details.get('course', {}) if isinstance(additional_details, dict) else {}
                receipt_number = course_data.get('receipt_number')
            
            # Check if fees amount is valid and greater than 0
            if fees_amount:
                try:
                    fees_amount_float = float(str(fees_amount).replace(',', '').strip())
                    if fees_amount_float > 0:
                        logger.info(f"Creating payment record for member {new_id} with amount: {fees_amount_float}")
                        
                        # Determine payment type based on membership type
                        membership_type = mapped_payload.get('membership_plan') or mapped_payload.get('membership_type', '').lower()
                        payment_type_code = 'OTHER'
                        if membership_type in ['gold', 'platinum', 'diamond']:
                            payment_type_code = f'MEMBERSHIP_{membership_type.upper()}'
                        
                        # Get payment type ID
                        from app.services.supabase_client import get_client
                        supabase = get_client()
                        payment_type_result = supabase.table("payment_types")\
                            .select("id")\
                            .eq("code", payment_type_code)\
                            .eq("is_active", True)\
                            .limit(1)\
                            .execute()
                        
                        payment_type_id = None
                        if payment_type_result.data and len(payment_type_result.data) > 0:
                            payment_type_id = payment_type_result.data[0].get('id')
                        else:
                            # Fallback to MEMBERSHIP_GOLD or OTHER
                            fallback_code = 'MEMBERSHIP_GOLD' if membership_type == 'gold' else 'OTHER'
                            fallback_result = supabase.table("payment_types")\
                                .select("id")\
                                .eq("code", fallback_code)\
                                .eq("is_active", True)\
                                .limit(1)\
                                .execute()
                            if fallback_result.data and len(fallback_result.data) > 0:
                                payment_type_id = fallback_result.data[0].get('id')
                        
                        # Create payment payload
                        payment_payload = {
                            "member_id": new_id,
                            "amount": fees_amount_float,
                            "payment_method": "cash",  # Default, can be updated
                            "payment_type_id": payment_type_id,
                            "payment_date": fees_paid_date or datetime.utcnow().isoformat() + "+00:00",
                            "status": "completed",
                            "location_id": mapped_payload.get('location_id'),
                            "created_by": user.get("userId") or user.get("id"),
                            "receipt_number": receipt_number or f"RCP-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}",
                            "notes": f"Payment received during member registration. Membership Type: {membership_type or 'Standard'}"
                        }
                        
                        # Create payment record
                        payment_id = create_doc("payments", payment_payload)
                        logger.info(f"Payment record created for member {new_id}: payment_id={payment_id}")
                        
                        # Send payment receipt email with PDF
                        if member_email:
                            try:
                                from app.services.receipt_generator import generate_receipt_pdf
                                from app.services.email_templates import get_payment_receipt_email_template
                                
                                # Get payment details for email
                                payment_doc = get_doc("payments", payment_id)
                                invoice_number = payment_doc.get('invoice_number', payment_payload.get('invoice_number', ''))
                                transaction_id = payment_doc.get('transaction_id', payment_payload.get('transaction_id', ''))
                                
                                # Get payment type name
                                payment_type_name = "Membership"
                                if payment_type_id:
                                    try:
                                        payment_type_result = supabase.table("payment_types").select("*").eq("id", payment_type_id).execute()
                                        if payment_type_result.data:
                                            payment_type = payment_type_result.data[0]
                                            payment_type_name = payment_type.get('name', 'Membership')
                                            if payment_type.get('description'):
                                                payment_type_name = f"{payment_type_name} ({payment_type.get('description')})"
                                    except Exception as e:
                                        logger.warning(f"Failed to get payment type: {str(e)}")
                                
                                # Generate PDF receipt
                                attachments = []
                                try:
                                    pdf_content = generate_receipt_pdf(
                                        payment_id=payment_id,
                                        receipt_number=payment_payload.get('receipt_number', ''),
                                        member_name=member_name,
                                        member_id=mapped_payload.get('membership_id', ''),
                                        amount=fees_amount_float,
                                        payment_method=payment_payload.get('payment_method', 'cash'),
                                        payment_type=payment_type_name,
                                        payment_date=payment_payload.get('payment_date', datetime.utcnow().isoformat()),
                                        invoice_number=invoice_number,
                                        transaction_id=transaction_id
                                    )
                                    if pdf_content and isinstance(pdf_content, bytes) and len(pdf_content) > 0:
                                        attachments.append({
                                            'filename': f'Receipt_{invoice_number or payment_id}.pdf',
                                            'content': pdf_content
                                        })
                                        logger.info(f"PDF receipt generated for payment {payment_id}, size: {len(pdf_content)} bytes")
                                except Exception as pdf_error:
                                    logger.error(f"Failed to generate PDF receipt for payment {payment_id}: {str(pdf_error)}", exc_info=True)
                                
                                # Get email template
                                email_subject, email_html = get_payment_receipt_email_template(
                                    member_name=member_name,
                                    amount=fees_amount_float,
                                    invoice_number=invoice_number,
                                    transaction_id=transaction_id,
                                    payment_date=payment_payload.get('payment_date', datetime.utcnow().isoformat()),
                                    payment_method=payment_payload.get('payment_method', 'cash'),
                                    payment_type=payment_type_name
                                )
                                
                                # Plain text fallback
                                email_body = f"""
Dear {member_name},

Thank you for your payment of ₹{fees_amount_float:,.2f}.

Invoice Number: {invoice_number}
Transaction ID: {transaction_id}
Payment Date: {payment_payload.get('payment_date', datetime.utcnow().isoformat())}
Payment Method: {payment_payload.get('payment_method', 'cash')}
Payment Type: {payment_type_name}

Best regards,
TheXL Gym Team
                                """
                                
                                # Send email with PDF attachment
                                from app.services.notifications import send_email
                                email_attachments = attachments if attachments and len(attachments) > 0 else None
                                email_result = await send_email(
                                    to=member_email,
                                    subject=email_subject,
                                    body=email_body.strip(),
                                    html=email_html,
                                    attachments=email_attachments
                                )
                                logger.info(f"Payment receipt email sent to {member_email} for payment {payment_id} with {'PDF attachment' if email_attachments else 'no attachment'}. Result: {email_result.get('info', email_result.get('error'))}")
                            except Exception as payment_email_error:
                                logger.warning(f"Failed to send payment receipt email for member {new_id}: {str(payment_email_error)}", exc_info=True)
                except (ValueError, TypeError) as amount_error:
                    logger.warning(f"Invalid fees amount format: {fees_amount}, error: {str(amount_error)}")
        except Exception as payment_error:
            # Don't fail member creation if payment creation fails
            logger.warning(f"Failed to create payment record/email for member {new_id}: {str(payment_error)}", exc_info=True)
        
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


@router.get("/count")
async def get_members_count(
    location_id: str = Query(None),
    user=Depends(get_current_user)
):
    """Get total count of members for generating sequential IDs"""
    import logging
    from app.services.supabase_client import get_admin_client
    from fastapi import HTTPException
    from fastapi.responses import JSONResponse
    
    logger = logging.getLogger(__name__)
    
    try:
        # Validate user object
        if not user:
            logger.warning("No user object provided to get_members_count")
            return JSONResponse(content={"count": 0}, status_code=200)
        
        # Use admin client to bypass RLS
        supabase = get_admin_client()
        if not supabase:
            logger.error("Failed to get Supabase client")
            return JSONResponse(content={"count": 0}, status_code=200)
        
        # Check if user is super admin
        user_role = (user.get("role") or "").lower()
        is_super_admin = user_role in ("superadmin", "super_admin", "accountant")
        
        # Build count query - NO location filtering, shows ALL members always
        try:
            query = supabase.table("members").select("*", count="exact").limit(0)
            # NO location filter - shows ALL members always
        
            logger.info(f"[MEMBERS COUNT] Query - NO location filter, user_role={user_role}")
            # Execute query
            result = query.execute()
            
            # Extract count
            count = 0
            if hasattr(result, 'count') and result.count is not None:
                count = int(result.count)
            else:
                # Fallback: try to get actual data count
                logger.warning(f"[MEMBERS COUNT] No count attribute, trying fallback")
                fallback_result = supabase.table("members").select("id").limit(1).execute()
                if fallback_result.data:
                    # If we got data, try to get full count
                    full_result = supabase.table("members").select("id").execute()
                    count = len(full_result.data or [])
                    logger.info(f"[MEMBERS COUNT] Fallback count: {count}")
            
            logger.info(f"[MEMBERS COUNT] Result: {count} members (NO location filter applied)")
            return JSONResponse(content={"count": count}, status_code=200)
            
        except Exception as query_error:
            logger.error(f"Error executing count query: {str(query_error)}", exc_info=True)
            return JSONResponse(content={"count": 0}, status_code=200)
        
    except HTTPException as http_exc:
        # Re-raise HTTP exceptions (like 401) so frontend can handle them
        raise
    except Exception as e:
        logger.error(f"Error getting members count: {str(e)}", exc_info=True)
        # Always return a valid response instead of crashing
        return JSONResponse(content={"count": 0}, status_code=200)


@router.get("/{member_id}", response_model=Member | dict)
async def get_member(member_id: str, user=Depends(get_current_user)):
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    # REMOVED location check - all members accessible to all users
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
    from app.services.supabase_client import get_admin_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_admin_client()
        
        # REMOVED ALL LOCATION FILTERING - Show ALL members always, no exceptions
        # Location filtering completely disabled to ensure all members are visible
        final_location = None  # Never filter by location
        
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
            # Fetch ALL members - NO location filtering at all
            search_query = supabase.table("members").select("*").order("created_at", desc=True).limit(10000)
            # NO location filter - shows ALL members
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
            # Get total count - NO location filtering, shows ALL members
            count_query = supabase.table("members").select("id", count="exact")
            # NO location filter - shows ALL members
            if status:
                count_query = count_query.eq("status", status)
            
            logger.info(f"[MEMBERS] Count query - status={status}, NO location filter")
            count_result = count_query.execute()
            
            # Use the same pattern as other endpoints in the codebase
            if hasattr(count_result, 'count') and count_result.count is not None:
                total_count = count_result.count
            else:
                # Fallback: fetch all and count if count attribute is not available
                # NO location filter - shows ALL members
                all_query = supabase.table("members").select("id")
                if status:
                    all_query = all_query.eq("status", status)
                logger.info(f"[MEMBERS] Fallback count query - fetching all IDs, status={status}")
                all_result = all_query.execute()
                total_count = len(all_result.data or [])
                logger.info(f"[MEMBERS] Fallback count result: {total_count} members found")
            
            # Log for debugging
            logger.info(f"[MEMBERS] Count query result: total_count={total_count}, has_count_attr={hasattr(count_result, 'count')}, count_value={getattr(count_result, 'count', None)}")
            
            # Get paginated data - NO location filtering, shows ALL members
            query = supabase.table("members").select("*").order("created_at", desc=True)
            # NO location filter - shows ALL members always
            
            # Apply status filter only
            if status:
                query = query.eq("status", status)
            
            # Apply pagination using range
            query = query.range(offset, offset + limit - 1)
            
            logger.info(f"[MEMBERS] Data query - page={page}, limit={limit}, status={status}, NO location filter")
            result = query.execute()
            members = result.data if result.data else []
            
            # Log for debugging
            logger.info(f"[MEMBERS] Data query result: total_count={total_count}, returned={len(members)} members, first_member_id={members[0].get('id') if members else 'N/A'}")
        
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
    import logging
    from app.services.supabase_client import get_admin_client
    
    logger = logging.getLogger(__name__)
    
    try:
        # Check location access (unless superadmin)
        doc = get_doc("members", member_id)
        if not doc:
            raise HTTPException(status_code=404, detail="Member not found")
        
        # Super admin can delete any member, others are restricted by location
        user_role = (user.get("role") or "").lower()
        is_super_admin = user_role in ("superadmin", "super_admin", "accountant")
        
        if not is_super_admin:
            location_filter = get_location_filter(user)
            if location_filter and doc.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied to this member")
        
        # Use admin Supabase client to bypass RLS
        supabase = get_admin_client()
        result = supabase.table("members").delete().eq("id", member_id).execute()
        
        logger.info(f"Successfully deleted member {member_id}")
        return {"ok": True}
    except HTTPException:
        # Re-raise HTTP exceptions
        raise
    except Exception as e:
        logger.error(f"Error deleting member {member_id}: {str(e)}", exc_info=True)
        error_msg = str(e)
        
        # Check for foreign key constraint violation
        # Note: After running the migration script, most constraints will be CASCADE,
        # so this error should rarely occur. If it does, there might be a constraint
        # that wasn't updated or a custom constraint blocking deletion.
        if "foreign key" in error_msg.lower() or "23503" in error_msg:
            raise HTTPException(
                status_code=400, 
                detail="Cannot delete member: member has related records that prevent deletion. Please run the migration script to update foreign key constraints, or contact support."
            )
        
        raise HTTPException(status_code=500, detail=f"Failed to delete member: {error_msg}")


