from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter
import logging

router = APIRouter(prefix="/payments", tags=["payments"])


@router.get("")
async def list_payments(
    status: str = None,
    dateFrom: str = None,
    dateTo: str = None,
    memberId: str = None,
    member_id: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get all payments with optional filters"""
    location_filter = get_location_filter(user)
    where = []
    
    if status:
        where.append(("status", "==", status))
    # Support both memberId and member_id for compatibility
    member_filter = memberId or member_id
    if member_filter:
        where.append(("member_id", "==", member_filter))
    # Use explicit location_id if provided, otherwise use user's location
    location_to_filter = location_id or location_filter
    if location_to_filter:
        where.append(("location_id", "==", location_to_filter))
    
    payments = list_docs("payments", limit=2000, where=where or None)
    
    # Filter by date if provided
    if dateFrom or dateTo:
        filtered = []
        for p in payments:
            payment_date = p.get("payment_date") or p.get("created_at", "")
            if dateFrom and payment_date < dateFrom:
                continue
            if dateTo and payment_date > dateTo:
                continue
            filtered.append(p)
        payments = filtered
    
    return payments


@router.get("/stats")
async def get_payment_stats(
    dateFrom: str = None,
    dateTo: str = None,
    user=Depends(get_current_user)
):
    """Get payment statistics"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    
    payments = list_docs("payments", limit=5000, where=where)
    
    # Filter by date if provided
    if dateFrom or dateTo:
        filtered = []
        for p in payments:
            payment_date = p.get("payment_date") or p.get("created_at", "")
            if dateFrom and payment_date < dateFrom:
                continue
            if dateTo and payment_date > dateTo:
                continue
            filtered.append(p)
        payments = filtered
    
    completed = [p for p in payments if p.get("status") == "completed"]
    pending = [p for p in payments if p.get("status") == "pending"]
    
    total_revenue = sum(p.get("amount", 0) for p in completed)
    avg_payment = total_revenue / len(completed) if completed else 0
    
    return {
        "total_revenue": total_revenue,
        "pending_payments": len(pending),
        "completed_payments": len(completed),
        "average_payment": avg_payment,
        "total_transactions": len(payments)
    }


@router.get("/{payment_id}")
async def get_payment(payment_id: str, user=Depends(get_current_user)):
    """Get payment by ID"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    return payment


@router.post("")
async def create_payment(payload: dict, user=Depends(get_current_user)):
    """Create a new payment"""
    import logging
    
    logger = logging.getLogger(__name__)
    
    # Set location from user context if not provided
    if not payload.get("location_id"):
        user_role = (user.get("role") or "").lower()
        location_id = user.get("location_id")
        # Superadmin can set any location, others use their location
        if user_role not in ("superadmin", "super_admin") and location_id:
            payload["location_id"] = location_id
        elif user_role in ("superadmin", "super_admin") and not payload.get("location_id"):
            # Superadmin should provide location_id explicitly if needed
            pass
    
    # Ensure required fields
    if not payload.get("member_id"):
        raise HTTPException(status_code=400, detail="member_id is required")
    if not payload.get("amount"):
        raise HTTPException(status_code=400, detail="amount is required")
    
    # Convert amount to float if it's a string
    if isinstance(payload.get("amount"), str):
        try:
            payload["amount"] = float(payload["amount"])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid amount format")
    
    # Convert date strings to proper timestamps
    # payment_date: convert YYYY-MM-DD to TIMESTAMP WITH TIME ZONE
    if payload.get("payment_date"):
        try:
            payment_date_str = str(payload["payment_date"]).strip()
            # If it's just a date (YYYY-MM-DD), add time component
            if len(payment_date_str) == 10 and payment_date_str.count("-") == 2:
                # Add time component (default to noon UTC)
                payment_date_str = f"{payment_date_str}T12:00:00+00:00"
            # If it doesn't have timezone, add UTC
            elif "T" in payment_date_str and "+" not in payment_date_str and "Z" not in payment_date_str:
                payment_date_str = f"{payment_date_str}+00:00"
            elif "Z" in payment_date_str:
                payment_date_str = payment_date_str.replace("Z", "+00:00")
            payload["payment_date"] = payment_date_str
        except Exception as e:
            logger.warning(f"Error parsing payment_date: {e}, using current time")
            payload["payment_date"] = datetime.utcnow().isoformat() + "+00:00"
    
    # due_date: convert YYYY-MM-DD to TIMESTAMP WITH TIME ZONE
    if payload.get("due_date"):
        try:
            due_date_str = str(payload["due_date"]).strip()
            # If it's just a date (YYYY-MM-DD), add time component
            if len(due_date_str) == 10 and due_date_str.count("-") == 2:
                # Add time component (default to end of day UTC)
                due_date_str = f"{due_date_str}T23:59:59+00:00"
            # If it doesn't have timezone, add UTC
            elif "T" in due_date_str and "+" not in due_date_str and "Z" not in due_date_str:
                due_date_str = f"{due_date_str}+00:00"
            elif "Z" in due_date_str:
                due_date_str = due_date_str.replace("Z", "+00:00")
            payload["due_date"] = due_date_str
        except Exception as e:
            logger.warning(f"Error parsing due_date: {e}, removing invalid date")
            # If parsing fails, remove it so it doesn't cause issues
            del payload["due_date"]
    
    # Remove None, empty string, or undefined values to avoid database errors
    # Also explicitly remove due_date if it's empty or invalid to avoid schema cache errors
    # List of valid database columns to prevent sending invalid fields
    valid_columns = {
        "id", "member_id", "amount", "payment_method", "payment_plan", "payment_type",
        "payment_date", "due_date", "status", "invoice_number", "transaction_id",
        "receipt_number", "description", "notes", "location_id", "created_by",
        "updated_by", "refunded_at", "refunded_by", "refund_reason", "refund_amount",
        "created_at", "updated_at"
    }
    
    cleaned_payload = {}
    for key, value in payload.items():
        # Skip invalid columns
        if key not in valid_columns:
            logger.warning(f"Skipping invalid column: {key}")
            continue
            
        if value is not None and value != "" and value != "undefined":
            # Special handling for due_date - only include if it's a valid non-empty value
            # Skip due_date entirely if it's empty to avoid PostgREST schema cache errors
            if key == "due_date":
                if isinstance(value, str):
                    value_stripped = value.strip()
                    if value_stripped and len(value_stripped) >= 10:
                        cleaned_payload[key] = value
                    # Skip if empty or invalid
                elif value:  # Not a string but has a value (datetime object, etc.)
                    cleaned_payload[key] = value
                # Otherwise skip it completely
            # Special handling for transaction_id - only include if it's a valid non-empty value
            # Skip transaction_id entirely if it's empty to avoid PostgREST schema cache errors
            elif key == "transaction_id":
                if isinstance(value, str):
                    value_stripped = value.strip()
                    if value_stripped:
                        cleaned_payload[key] = value_stripped
                    # Skip if empty
                elif value:  # Not a string but has a value
                    cleaned_payload[key] = value
                # Otherwise skip it completely
            # Special handling for description - make it optional (can be empty)
            elif key == "description":
                if isinstance(value, str) and value.strip():
                    cleaned_payload[key] = value.strip()
                # Skip empty descriptions
            else:
                cleaned_payload[key] = value
    
    # Get user ID - use userId or id (both are set by get_current_user)
    user_id = user.get("userId") or user.get("id")
    if user_id:
        # Verify user exists in database before setting created_by
        try:
            user_doc = get_doc("users", user_id)
            if user_doc:
                cleaned_payload["created_by"] = user_id
                logger.info(f"Setting created_by to user_id: {user_id}")
            else:
                logger.warning(f"User {user_id} not found in database, payment will be created without created_by")
                # Don't set created_by if user doesn't exist to avoid foreign key violation
        except Exception as user_check_error:
            logger.warning(f"Error checking user existence: {user_check_error}, payment will be created without created_by")
    else:
        logger.warning("No user ID found in user object, payment will be created without created_by")
    
    cleaned_payload["created_at"] = datetime.utcnow().isoformat() + "+00:00"
    cleaned_payload["status"] = cleaned_payload.get("status", "completed")
    
    # Generate invoice number if not provided
    if not cleaned_payload.get("invoice_number"):
        cleaned_payload["invoice_number"] = f"INV-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}"
    
    # Set default payment_date if not provided
    if not cleaned_payload.get("payment_date"):
        cleaned_payload["payment_date"] = datetime.utcnow().isoformat() + "+00:00"
    
    # Validate required fields before attempting insert
    if not cleaned_payload.get("member_id"):
        raise HTTPException(status_code=400, detail="member_id is required")
    if not cleaned_payload.get("amount"):
        raise HTTPException(status_code=400, detail="amount is required")
    
    # Validate member exists
    member_doc = get_doc("members", cleaned_payload.get("member_id"))
    if not member_doc:
        raise HTTPException(status_code=400, detail=f"Member with ID {cleaned_payload.get('member_id')} does not exist")
    
    # Validate location exists if provided
    if cleaned_payload.get("location_id"):
        location_doc = get_doc("locations", cleaned_payload.get("location_id"))
        if not location_doc:
            logger.warning(f"Location {cleaned_payload.get('location_id')} not found, but continuing with payment creation")
            # Remove invalid location_id to avoid foreign key error
            del cleaned_payload["location_id"]
    
    payment_id = None
    try:
        logger.info(f"Creating payment with payload keys: {list(cleaned_payload.keys())}")
        logger.info(f"Payment data: member_id={cleaned_payload.get('member_id')}, amount={cleaned_payload.get('amount')}, status={cleaned_payload.get('status')}, created_by={cleaned_payload.get('created_by')}")
        payment_id = create_doc("payments", cleaned_payload)
        logger.info(f"Payment created successfully with ID: {payment_id}")
    except Exception as e:
        error_msg = str(e)
        logger.error(f"Error creating payment: {error_msg}", exc_info=True)
        logger.error(f"Payload keys: {list(cleaned_payload.keys())}")
        logger.error(f"Payload sample: member_id={cleaned_payload.get('member_id')}, amount={cleaned_payload.get('amount')}, created_by={cleaned_payload.get('created_by')}")
        
        # Check if it's a schema cache error for transaction_id or due_date
        if "PGRST204" in error_msg or ("schema cache" in error_msg.lower() and ("transaction_id" in error_msg.lower() or "due_date" in error_msg.lower())):
            # Remove the problematic column and retry
            problematic_column = "transaction_id" if "transaction_id" in error_msg.lower() else "due_date"
            logger.warning(f"{problematic_column} column not found in schema cache, removing it and retrying")
            cleaned_payload_retry = {k: v for k, v in cleaned_payload.items() if k != problematic_column}
            try:
                payment_id = create_doc("payments", cleaned_payload_retry)
                logger.info(f"Payment created successfully without {problematic_column} with ID: {payment_id}")
                # Payment created successfully, skip remaining error handling
            except Exception as retry_error:
                # If retry also fails, continue to error handling below
                error_msg = str(retry_error)
                logger.error(f"Retry also failed: {error_msg}")
        
        # Only process other errors if payment_id is still None (payment not created)
        if payment_id is None:
            # Provide more helpful error messages
            if "foreign key" in error_msg.lower() or "violates foreign key" in error_msg.lower() or "23503" in error_msg:
                if "member_id" in error_msg.lower() or "members" in error_msg.lower():
                    raise HTTPException(status_code=400, detail=f"Invalid member_id: The member with ID {cleaned_payload.get('member_id')} does not exist in the database")
                elif "location_id" in error_msg.lower() or "locations" in error_msg.lower():
                    raise HTTPException(status_code=400, detail=f"Invalid location_id: The location does not exist in the database")
                elif "created_by" in error_msg.lower() or "users" in error_msg.lower():
                    # If created_by is causing the issue, remove it and try again
                    logger.warning("created_by foreign key violation, removing it and retrying")
                    cleaned_payload_without_user = {k: v for k, v in cleaned_payload.items() if k != "created_by"}
                    try:
                        payment_id = create_doc("payments", cleaned_payload_without_user)
                        logger.info(f"Payment created successfully without created_by with ID: {payment_id}")
                    except Exception as retry_error:
                        raise HTTPException(status_code=400, detail=f"Invalid user: The user does not exist in the database. Error: {str(retry_error)}")
                else:
                    raise HTTPException(status_code=400, detail=f"Foreign key violation: {error_msg}")
            elif "column" in error_msg.lower() and "does not exist" in error_msg.lower():
                raise HTTPException(status_code=500, detail=f"Database schema error: {error_msg}. Please run the schema migration to add missing columns.")
            elif "not null" in error_msg.lower() or "null value" in error_msg.lower():
                raise HTTPException(status_code=400, detail=f"Required field missing: {error_msg}")
            else:
                # Return the actual error message for debugging
                raise HTTPException(status_code=500, detail=f"Failed to create payment: {error_msg}")
    
    # Ensure payment_id was created
    if not payment_id:
        raise HTTPException(status_code=500, detail="Failed to create payment: Payment ID was not generated")
    
    # Create notification and send email if payment is completed
    if cleaned_payload.get("status") == "completed":
        try:
            from app.services.supabase_client import get_client
            from app.services.notifications import send_email
            
            logger = logging.getLogger(__name__)
            supabase = get_client()
            
            # Get member details for notification and email
            member = get_doc("members", cleaned_payload.get("member_id"))
            if member:
                member_name = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip() or member.get('name', 'Member')
                member_email = member.get('email')
                amount = cleaned_payload.get("amount", 0)
                
                # Create notifications for location admins
                payment_location_id = cleaned_payload.get("location_id") or member.get("location_id")
                if payment_location_id:
                    from app.services.notification_helper import create_notifications_for_location_admins
                    create_notifications_for_location_admins(
                        title="Payment Received",
                        body=f"Payment of ₹{amount} received from {member_name}",
                        location_id=payment_location_id,
                        notification_type="success",
                        member_id=cleaned_payload.get("member_id")
                    )
                else:
                    # Fallback: create a general notification
                    from app.services.notification_helper import create_notification
                    create_notification(
                        title="Payment Received",
                        body=f"Payment of ₹{amount} received from {member_name}",
                        notification_type="success",
                        member_id=cleaned_payload.get("member_id")
                    )
                logger.info(f"Notifications created for payment: {payment_id}")
                
                # Send email receipt to member if email is available
                if member_email:
                    try:
                        email_subject = f"Payment Receipt - Invoice {cleaned_payload.get('invoice_number', 'N/A')}"
                        email_body = f"""
Dear {member_name},

Thank you for your payment of ₹{amount}.

Invoice Number: {cleaned_payload.get('invoice_number', 'N/A')}
Payment Date: {cleaned_payload.get('payment_date', datetime.utcnow().isoformat())}
Payment Method: {cleaned_payload.get('payment_method', 'N/A')}

Description: {cleaned_payload.get('description', 'Membership Payment')}

This email serves as your payment receipt.

Best regards,
TheXL Gym Team
                        """
                        
                        # Send email (currently stub - will be implemented with actual email service)
                        await send_email(
                            to=member_email,
                            subject=email_subject,
                            body=email_body.strip()
                        )
                        logger.info(f"Email receipt sent to {member_email} for payment {payment_id}")
                        
                        # TODO: Attach receipt PDF and rules PDF to email
                        # This requires PDF generation library (like reportlab or weasyprint)
                        # and file attachment support in email service
                    except Exception as email_error:
                        logger.warning(f"Failed to send email receipt for payment {payment_id}: {str(email_error)}")
        except Exception as notif_error:
            # Don't fail payment creation if notification/email fails
            logger.warning(f"Failed to create notification/email for payment {payment_id}: {str(notif_error)}")
    
    return {"id": payment_id, "invoice_number": cleaned_payload.get("invoice_number", "")}


@router.patch("/{payment_id}")
async def update_payment(payment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a payment"""
    logger = logging.getLogger(__name__)
    
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    # Convert amount to float if it's a string
    if payload.get("amount") and isinstance(payload.get("amount"), str):
        try:
            payload["amount"] = float(payload["amount"])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid amount format")
    
    # Convert date strings to proper timestamps (same logic as create_payment)
    # payment_date: convert YYYY-MM-DD to TIMESTAMP WITH TIME ZONE
    if payload.get("payment_date"):
        try:
            payment_date_str = str(payload["payment_date"]).strip()
            # If it's just a date (YYYY-MM-DD), add time component
            if len(payment_date_str) == 10 and payment_date_str.count("-") == 2:
                # Add time component (default to noon UTC)
                payment_date_str = f"{payment_date_str}T12:00:00+00:00"
            # If it doesn't have timezone, add UTC
            elif "T" in payment_date_str and "+" not in payment_date_str and "Z" not in payment_date_str:
                payment_date_str = f"{payment_date_str}+00:00"
            elif "Z" in payment_date_str:
                payment_date_str = payment_date_str.replace("Z", "+00:00")
            payload["payment_date"] = payment_date_str
        except Exception as e:
            logger.warning(f"Error parsing payment_date: {e}, using current time")
            payload["payment_date"] = datetime.utcnow().isoformat() + "+00:00"
    
    # due_date: convert YYYY-MM-DD to TIMESTAMP WITH TIME ZONE
    if payload.get("due_date"):
        try:
            due_date_str = str(payload["due_date"]).strip()
            # If it's just a date (YYYY-MM-DD), add time component
            if len(due_date_str) == 10 and due_date_str.count("-") == 2:
                # Add time component (default to end of day UTC)
                due_date_str = f"{due_date_str}T23:59:59+00:00"
            # If it doesn't have timezone, add UTC
            elif "T" in due_date_str and "+" not in due_date_str and "Z" not in due_date_str:
                due_date_str = f"{due_date_str}+00:00"
            elif "Z" in due_date_str:
                due_date_str = due_date_str.replace("Z", "+00:00")
            payload["due_date"] = due_date_str
        except Exception as e:
            logger.warning(f"Error parsing due_date: {e}, removing invalid date")
            # If parsing fails, remove it so it doesn't cause issues
            del payload["due_date"]
    
    # List of valid database columns to prevent sending invalid fields
    valid_columns = {
        "id", "member_id", "amount", "payment_method", "payment_plan", "payment_type",
        "payment_date", "due_date", "status", "invoice_number", "transaction_id",
        "receipt_number", "description", "notes", "location_id", "created_by",
        "updated_by", "refunded_at", "refunded_by", "refund_reason", "refund_amount",
        "created_at", "updated_at"
    }
    
    # Clean payload - remove None, empty string, or undefined values
    cleaned_payload = {}
    for key, value in payload.items():
        # Skip invalid columns
        if key not in valid_columns:
            logger.warning(f"Skipping invalid column: {key}")
            continue
            
        if value is not None and value != "" and value != "undefined":
            # Special handling for due_date - only include if it's a valid non-empty value
            if key == "due_date":
                if isinstance(value, str):
                    value_stripped = value.strip()
                    if value_stripped and len(value_stripped) >= 10:
                        cleaned_payload[key] = value
                elif value:  # Not a string but has a value
                    cleaned_payload[key] = value
            # Special handling for transaction_id - only include if it's a valid non-empty value
            elif key == "transaction_id":
                if isinstance(value, str):
                    value_stripped = value.strip()
                    if value_stripped:
                        cleaned_payload[key] = value_stripped
                elif value:  # Not a string but has a value
                    cleaned_payload[key] = value
            # Special handling for description - make it optional (can be empty)
            elif key == "description":
                if isinstance(value, str) and value.strip():
                    cleaned_payload[key] = value.strip()
            else:
                cleaned_payload[key] = value
    
    # Add update metadata
    cleaned_payload["updated_at"] = datetime.utcnow().isoformat() + "+00:00"
    user_id = user.get("userId") or user.get("id")
    if user_id:
        # Verify user exists before setting updated_by
        try:
            user_doc = get_doc("users", user_id)
            if user_doc:
                cleaned_payload["updated_by"] = user_id
            else:
                logger.warning(f"User {user_id} not found in database, payment will be updated without updated_by")
        except Exception as user_check_error:
            logger.warning(f"Error checking user existence: {user_check_error}, payment will be updated without updated_by")
    else:
        logger.warning("No user ID found in user object, payment will be updated without updated_by")
    
    # If marking as completed, add transaction ID if not present
    if cleaned_payload.get("status") == "completed" and not payment.get("transaction_id") and not cleaned_payload.get("transaction_id"):
        cleaned_payload["transaction_id"] = f"TXN-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}"
        if not cleaned_payload.get("payment_date"):
            cleaned_payload["payment_date"] = datetime.utcnow().isoformat() + "+00:00"
    
    # Validate member exists if member_id is being updated
    if cleaned_payload.get("member_id"):
        member_doc = get_doc("members", cleaned_payload.get("member_id"))
        if not member_doc:
            raise HTTPException(status_code=400, detail=f"Member with ID {cleaned_payload.get('member_id')} does not exist")
    
    # Validate location exists if location_id is being updated
    if cleaned_payload.get("location_id"):
        location_doc = get_doc("locations", cleaned_payload.get("location_id"))
        if not location_doc:
            logger.warning(f"Location {cleaned_payload.get('location_id')} not found, removing invalid location_id")
            del cleaned_payload["location_id"]
    
    # Attempt update with error handling
    try:
        logger.info(f"Updating payment {payment_id} with payload keys: {list(cleaned_payload.keys())}")
        update_doc("payments", payment_id, cleaned_payload)
        logger.info(f"Payment {payment_id} updated successfully")
    except Exception as e:
        error_msg = str(e)
        logger.error(f"Error updating payment {payment_id}: {error_msg}", exc_info=True)
        logger.error(f"Payload keys: {list(cleaned_payload.keys())}")
        
        # Check if it's a schema cache error for transaction_id or due_date
        if "PGRST204" in error_msg or ("schema cache" in error_msg.lower() and ("transaction_id" in error_msg.lower() or "due_date" in error_msg.lower())):
            # Remove the problematic column and retry
            problematic_column = "transaction_id" if "transaction_id" in error_msg.lower() else "due_date"
            logger.warning(f"{problematic_column} column not found in schema cache, removing it and retrying")
            cleaned_payload_retry = {k: v for k, v in cleaned_payload.items() if k != problematic_column}
            try:
                update_doc("payments", payment_id, cleaned_payload_retry)
                logger.info(f"Payment {payment_id} updated successfully without {problematic_column}")
                return {"ok": True}
            except Exception as retry_error:
                error_msg = str(retry_error)
                logger.error(f"Retry also failed: {error_msg}")
        
        # Provide more helpful error messages
        if "foreign key" in error_msg.lower() or "violates foreign key" in error_msg.lower() or "23503" in error_msg:
            if "member_id" in error_msg.lower() or "members" in error_msg.lower():
                raise HTTPException(status_code=400, detail=f"Invalid member_id: The member does not exist in the database")
            elif "location_id" in error_msg.lower() or "locations" in error_msg.lower():
                raise HTTPException(status_code=400, detail=f"Invalid location_id: The location does not exist in the database")
            elif "updated_by" in error_msg.lower() or "users" in error_msg.lower():
                # If updated_by is causing the issue, remove it and try again
                logger.warning("updated_by foreign key violation, removing it and retrying")
                cleaned_payload_without_user = {k: v for k, v in cleaned_payload.items() if k != "updated_by"}
                try:
                    update_doc("payments", payment_id, cleaned_payload_without_user)
                    logger.info(f"Payment {payment_id} updated successfully without updated_by")
                    return {"ok": True}
                except Exception as retry_error:
                    raise HTTPException(status_code=400, detail=f"Invalid user: The user does not exist in the database. Error: {str(retry_error)}")
            else:
                raise HTTPException(status_code=400, detail=f"Foreign key violation: {error_msg}")
        elif "column" in error_msg.lower() and "does not exist" in error_msg.lower():
            raise HTTPException(status_code=500, detail=f"Database schema error: {error_msg}. Please run the schema migration to add missing columns.")
        elif "not null" in error_msg.lower() or "null value" in error_msg.lower():
            raise HTTPException(status_code=400, detail=f"Required field missing: {error_msg}")
        else:
            # Return the actual error message for debugging
            raise HTTPException(status_code=500, detail=f"Failed to update payment: {error_msg}")
    
    return {"ok": True}


@router.delete("/{payment_id}")
async def delete_payment(payment_id: str, user=Depends(get_current_user)):
    """Delete a payment"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    delete_doc("payments", payment_id)
    return {"ok": True}


@router.post("/{payment_id}/refund")
async def refund_payment(payment_id: str, payload: dict, user=Depends(get_current_user)):
    """Refund a payment"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    if payment.get("status") != "completed":
        raise HTTPException(status_code=400, detail="Can only refund completed payments")
    
    update_doc("payments", payment_id, {
        "status": "refunded",
        "refunded_at": datetime.utcnow().isoformat(),
        "refunded_by": user.get("userId") or user.get("id"),
        "refund_reason": payload.get("reason", ""),
        "refund_amount": payload.get("amount", payment.get("amount"))
    })
    
    return {"ok": True}
