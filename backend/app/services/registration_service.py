""
Service layer for member registration and onboarding.
"""
from datetime import datetime, timedelta
from typing import Dict, Any, Optional, List
import uuid

from fastapi import HTTPException, status
from google.cloud.firestore_v1 import FieldFilter

from app.services.firestore import db
from app.services.storage import storage_service
from app.models.registration_schemas import MemberRegistration, RegistrationResponse
from app.models.schemas import MemberCreate

class RegistrationService:
    """Service for handling member registration and onboarding."""
    
    def __init__(self):
        self.members_ref = db.collection("members")
        self.payments_ref = db.collection("payments")
    
    async def register_member(
        self, 
        registration: MemberRegistration,
        profile_picture: Optional[bytes] = None,
        id_proof: Optional[bytes] = None
    ) -> RegistrationResponse:
        """
        Register a new member with all their details.
        
        Args:
            registration: The member registration data
            profile_picture: Optional profile picture bytes
            id_proof: Optional ID proof document bytes
            
        Returns:
            RegistrationResponse with member details and next steps
            
        Raises:
            HTTPException: If registration fails
        """
        try:
            # Check if email or phone already exists
            if await self._member_exists(registration.email, registration.phone):
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail="A member with this email or phone already exists"
                )
            
            # Generate a unique member ID
            member_id = str(uuid.uuid4())
            
            # Upload files if provided
            file_urls = {}
            
            if profile_picture:
                # In a real app, you would save the file to storage
                # For now, we'll just store a placeholder
                file_urls["profile_picture"] = f"https://storage.googleapis.com/{storage_service.bucket.name}/members/{member_id}/profile.jpg"
            
            if id_proof:
                # In a real app, you would save the file to storage
                file_urls["id_proof"] = f"https://storage.googleapis.com/{storage_service.bucket.name}/members/{member_id}/id_proof.jpg"
            
            # Prepare member data for Firestore
            member_data = registration.model_dump()
            member_data.update({
                "id": member_id,
                "created_at": datetime.utcnow().isoformat(),
                "updated_at": datetime.utcnow().isoformat(),
                "status": "active",
                "membership_status": "active",
                "last_payment_date": datetime.utcnow().isoformat(),
                "next_payment_date": self._calculate_next_payment_date(
                    registration.start_date, 
                    registration.payment_plan
                ),
                "documents": file_urls,
                "tags": ["new_member"]
            })
            
            # Save to Firestore
            doc_ref = self.members_ref.document(member_id)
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
                "created_at": datetime.utcnow().isoformat(),
                "notes": "Initial membership payment"
            }
            self.payments_ref.add(payment_data)
            
            # Return the registration response
            return RegistrationResponse(
                member_id=member_id,
                full_name=f"{registration.first_name} {registration.last_name}",
                email=registration.email,
                membership_plan=registration.membership_plan,
                start_date=registration.start_date,
                amount_paid=registration.amount,
                payment_status="completed",
                next_steps=[
                    "Check your email for a welcome message and login details",
                    "Download our mobile app to access your membership",
                    "Book your first training session with a coach"
                ]
            )
            
        except HTTPException:
            raise
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Error during registration: {str(e)}"
            )
    
    async def _member_exists(self, email: str, phone: str) -> bool:
        """Check if a member with the given email or phone already exists."""
        try:
            # Check by email
            email_query = self.members_ref.where("email", "==", email).limit(1).get()
            if email_query:
                return True
                
            # Check by phone
            phone_query = self.members_ref.where("phone", "==", phone).limit(1).get()
            return len(phone_query) > 0
            
        except Exception as e:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail=f"Error checking member existence: {str(e)}"
            )
    
    def _calculate_next_payment_date(self, start_date: datetime, payment_plan: str) -> str:
        """Calculate the next payment date based on the payment plan."""
        if payment_plan == "monthly":
            next_date = start_date + timedelta(days=30)
        elif payment_plan == "quarterly":
            next_date = start_date + timedelta(days=90)
        elif payment_plan == "yearly":
            next_date = start_date + timedelta(days=365)
        else:
            next_date = start_date + timedelta(days=30)  # Default to monthly
            
        return next_date.isoformat()
    
    async def get_available_membership_plans(self) -> List[Dict[str, Any]]:
        """Get available membership plans with pricing and features."""
        return [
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

# Create a singleton instance
registration_service = RegistrationService()
