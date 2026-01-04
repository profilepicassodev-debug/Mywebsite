from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form, Query
from fastapi.responses import JSONResponse
from typing import Optional, List, Dict, Any
from datetime import date, datetime
import uuid
import os

from app.models.registration_schemas import (
    MemberRegistration, 
    RegistrationResponse,
    Gender,
    PaymentPlan,
    PaymentMethod,
    WorkoutFrequency,
    WorkoutExperience
)
from app.deps import get_current_user, get_location_filter
from app.services.supabase import create_doc, get_doc, update_doc, db
from app.services.storage import storage_service
from app.config import settings

router = APIRouter(prefix="/registrations", tags=["registrations"])


async def upload_file_to_storage(file: UploadFile, destination_path: str) -> str:
    """Upload a file to Supabase Storage"""
    try:
        result = await storage_service.upload_file(file, destination_path)
        return result.get("public_url", "")
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Could not upload file: {str(e)}"
        )


@router.post("", response_model=RegistrationResponse)
async def register_member(
    registration: MemberRegistration,
    profile_picture: Optional[UploadFile] = File(None),
    id_proof: Optional[UploadFile] = File(None),
    user = Depends(get_current_user)
):
    """
    Register a new member with all their details
    """
    try:
        # Generate a unique member ID
        member_id = str(uuid.uuid4())
        
        # Upload files if provided
        file_urls = {}
        
        if profile_picture:
            file_extension = os.path.splitext(profile_picture.filename)[1]
            file_path = f"members/{member_id}/profile{file_extension}"
            file_urls["profile_picture"] = await upload_file_to_storage(profile_picture, file_path)
        
        if id_proof:
            file_extension = os.path.splitext(id_proof.filename)[1]
            file_path = f"members/{member_id}/id_proof{file_extension}"
            file_urls["id_proof"] = await upload_file_to_storage(id_proof, file_path)
        
        # Prepare member data
        member_data = registration.model_dump()
        
        # Set location_id from user context if not provided
        if not member_data.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                member_data["location_id"] = location_id
            elif user.get("role") != "superadmin":
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Track which front desk user registered this member
        member_data.update({
            "id": member_id,
            "created_at": datetime.utcnow().isoformat(),
            "updated_at": datetime.utcnow().isoformat(),
            "status": "active",
            "membership_status": "active",
            "last_payment_date": datetime.utcnow().isoformat(),
            "next_payment_date": calculate_next_payment_date(registration.start_date, registration.payment_plan),
            "documents": file_urls,
            "created_by": user.get("uid"),  # Track front desk user who registered
            "registration_source": registration.source if hasattr(registration, 'source') else "walk-in"
        })
        
        # If this member came from an enquiry, link it
        if hasattr(registration, 'enquiry_id') and registration.enquiry_id:
            member_data["enquiry_id"] = registration.enquiry_id
        
        # Save to database
        create_doc("members", member_data, doc_id=member_id)
        
        # Create a payment record
        payment_data = {
            "member_id": member_id,
            "amount": registration.amount,
            "payment_date": datetime.utcnow().isoformat(),
            "payment_method": registration.payment_method,
            "payment_plan": registration.payment_plan,
            "status": "completed",
            "invoice_number": f"INV-{datetime.utcnow().strftime('%Y%m%d')}-{member_id[:8].upper()}",
            "created_at": datetime.utcnow().isoformat()
        }
        create_doc("payments", payment_data)
        
        # If member came from a referral, create referral call tracking
        if hasattr(registration, 'referral_id') and registration.referral_id:
            from app.services.supabase_client import get_client
            supabase = get_client()
            
            # Get referral details
            referral_result = supabase.table("referrals").select("*, referred_by(*)").eq("id", registration.referral_id).execute()
            if referral_result.data:
                referral = referral_result.data[0]
                assigned_to = referral.get("assigned_to") or user.get("userId") or user.get("id")
                
                # Create referral call tracking
                admission_time = datetime.utcnow()
                call_deadline = admission_time + timedelta(minutes=30)
                
                tracking_data = {
                    "referral_id": registration.referral_id,
                    "member_id": member_id,
                    "assigned_to": assigned_to,
                    "admission_time": admission_time.isoformat(),
                    "call_deadline": call_deadline.isoformat(),
                    "status": "pending"
                }
                
                supabase.table("referral_call_tracking").insert(tracking_data).execute()
        
        # Prepare response
        return {
            "member_id": member_id,
            "full_name": f"{registration.first_name} {registration.last_name}",
            "email": registration.email,
            "membership_plan": registration.membership_plan,
            "start_date": registration.start_date,
            "amount_paid": registration.amount,
            "payment_status": "completed",
            "next_steps": [
                "Check your email for a welcome message and login details",
                "Download our mobile app to access your membership",
                "Book your first training session with a coach"
            ]
        }
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error during registration: {str(e)}"
        )


def calculate_next_payment_date(start_date: date, payment_plan: PaymentPlan) -> str:
    """Calculate the next payment date based on the payment plan"""
    if payment_plan == PaymentPlan.MONTHLY:
        next_date = start_date.replace(month=start_date.month + 1)
    elif payment_plan == PaymentPlan.QUARTERLY:
        next_date = start_date.replace(month=start_date.month + 3)
    elif payment_plan == PaymentPlan.YEARLY:
        next_date = start_date.replace(year=start_date.year + 1)
    else:
        next_date = start_date.replace(month=start_date.month + 1)
    
    return next_date.isoformat()


@router.get("/plans", response_model=List[Dict[str, Any]])
async def get_membership_plans(
    location_id: str = Query(None, description="Filter by location"),
    user=Depends(get_current_user)
):
    """Get available membership plans from database"""
    try:
        supabase = get_client()
        
        # Get location filter from user if not provided
        location_filter = get_location_filter(user)
        final_location = location_id if location_id else location_filter
        
        # Build query
        query = supabase.table("membership_rates").select("*").eq("is_active", True)
        
        # Apply location filter if exists
        if final_location:
            query = query.eq("location_id", final_location)
        
        result = query.order("price", desc=False).execute()
        
        if not result.data:
            # Return default plans if no data in database
            return [
                {
                    "id": "basic",
                    "name": "Basic",
                    "price": 1999,
                    "currency": "INR",
                    "duration_months": 1,
                    "features": ["Gym Access", "Locker Access", "Basic Classes"],
                    "description": "Perfect for beginners"
                },
                {
                    "id": "standard",
                    "name": "Standard",
                    "price": 2999,
                    "currency": "INR",
                    "duration_months": 1,
                    "features": ["Gym Access", "Locker", "All Classes", "1 PT Session"],
                    "description": "Great for regular gym-goers"
                },
                {
                    "id": "premium",
                    "name": "Premium",
                    "price": 4999,
                    "currency": "INR",
                    "duration_months": 1,
                    "features": ["24/7 Access", "All Classes", "5 PT Sessions", "Nutrition Plan"],
                    "description": "The ultimate fitness experience"
                }
            ]
        
        # Transform database records to API format
        plans = []
        for plan in result.data:
            # Parse features from JSONB
            features = plan.get("features", [])
            if isinstance(features, str):
                import json
                try:
                    features = json.loads(features)
                except:
                    features = []
            
            plans.append({
                "id": plan["id"],
                "name": plan["name"],
                "price": float(plan["price"]),
                "currency": "INR",
                "duration_months": plan.get("duration_months", 1),
                "plan_type": plan.get("plan_type", "standard"),
                "features": features if isinstance(features, list) else [],
                "description": f"{plan['name']} - {plan.get('duration_months', 1)} month{'s' if plan.get('duration_months', 1) > 1 else ''} plan",
                "location_id": plan.get("location_id")
            })
        
        return plans
        
    except Exception as e:
        print(f"Error fetching membership plans: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch membership plans: {str(e)}")


@router.get("/check-email")
async def check_email_availability(email: str):
    """Check if an email is already registered"""
    from app.services.supabase import list_docs
    existing = list_docs("members", limit=1, where=[("email", "==", email)])
    return {"available": len(existing) == 0}


@router.get("/check-phone")
async def check_phone_availability(phone: str):
    """Check if a phone number is already registered"""
    from app.services.supabase import list_docs
    existing = list_docs("members", limit=1, where=[("phone", "==", phone)])
    return {"available": len(existing) == 0}
