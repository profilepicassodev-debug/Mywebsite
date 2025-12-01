from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form
from fastapi.responses import JSONResponse
from typing import Optional, List, Dict, Any
from datetime import date, datetime
import uuid
import os
from google.cloud import storage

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
from app.services.firestore import create_doc, get_doc, update_doc, db

router = APIRouter(prefix="/registrations", tags=["registrations"])

# Initialize Google Cloud Storage client (lazy initialization)
_storage_client = None
BUCKET_NAME = os.getenv("GOOGLE_STORAGE_BUCKET", "thexl-gym-app.appspot.com")

def get_storage_client():
    """Get or create Storage client."""
    global _storage_client
    if _storage_client is None:
        if os.getenv("GOOGLE_APPLICATION_CREDENTIALS") or os.getenv("FIRESTORE_EMULATOR_HOST"):
            _storage_client = storage.Client()
        else:
            # For development without credentials
            try:
                _storage_client = storage.Client()
            except Exception:
                pass
    return _storage_client

async def upload_file_to_storage(file: UploadFile, destination_path: str) -> str:
    """Upload a file to Google Cloud Storage"""
    try:
        client = get_storage_client()
        if client is None:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="Storage client not initialized. Set GOOGLE_APPLICATION_CREDENTIALS environment variable."
            )
        bucket = client.bucket(BUCKET_NAME)
        blob = bucket.blob(destination_path)
        
        # Upload the file
        contents = await file.read()
        blob.upload_from_string(
            contents,
            content_type=file.content_type
        )
        
        # Make the blob publicly viewable (optional)
        blob.make_public()
        return blob.public_url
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
        
        # Prepare member data for Firestore
        member_data = registration.model_dump()
        
        # Set location_id from user context if not provided
        if not member_data.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                member_data["location_id"] = location_id
            elif user.get("role") != "superadmin":
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        member_data.update({
            "id": member_id,
            "created_at": datetime.utcnow().isoformat(),
            "updated_at": datetime.utcnow().isoformat(),
            "status": "active",
            "membership_status": "active",
            "last_payment_date": datetime.utcnow().isoformat(),
            "next_payment_date": calculate_next_payment_date(registration.start_date, registration.payment_plan),
            "documents": file_urls
        })
        
        # Save to Firestore
        doc_ref = db.collection("members").document(member_id)
        doc_ref.set(member_data)
        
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
        db.collection("payments").add(payment_data)
        
        # Send welcome email (in production, you would use a background task)
        # await send_welcome_email(registration.email, registration.first_name)
        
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
async def get_membership_plans():
    """Get available membership plans"""
    plans = [
        {
            "id": "basic",
            "name": "Basic",
            "price": 1999,
            "currency": "INR",
            "billing_cycle": "monthly",
            "features": [
                "Gym Access",
                "Locker Access",
                "Basic Classes"
            ],
            "description": "Perfect for beginners who want to start their fitness journey"
        },
        {
            "id": "standard",
            "name": "Standard",
            "price": 2999,
            "currency": "INR",
            "billing_cycle": "monthly",
            "features": [
                "Gym Access",
                "Locker",
                "All Classes",
                "1 PT Session"
            ],
            "description": "Great for regular gym-goers who want more flexibility"
        },
        {
            "id": "premium",
            "name": "Premium",
            "price": 4999,
            "currency": "INR",
            "billing_cycle": "monthly",
            "features": [
                "24/7 Access",
                "All Classes",
                "5 PT Sessions",
                "Nutrition Plan",
                "Towel Service"
            ],
            "description": "The ultimate fitness experience with all the perks"
        },
        {
            "id": "annual",
            "name": "Annual (Save 15%)",
            "price": 50988,
            "currency": "INR",
            "billing_cycle": "yearly",
            "features": [
                "24/7 Access",
                "All Classes",
                "12 PT Sessions",
                "Nutrition Plan",
                "Towel Service",
                "Free Shaker Bottle",
                "1 Month Free"
            ],
            "description": "Best value with significant savings and exclusive benefits"
        }
    ]
    
    return plans

@router.get("/check-email")
async def check_email_availability(email: str):
    """Check if an email is already registered"""
    # In a real app, you would check your database
    # This is a simplified example
    return {"available": True}

@router.get("/check-phone")
async def check_phone_availability(phone: str):
    """Check if a phone number is already registered"""
    # In a real app, you would check your database
    # This is a simplified example
    return {"available": True}

# Add more endpoints as needed for the registration flow
