from __future__ import annotations

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime, date


# Location Models
class LocationCreate(BaseModel):
    name: str
    address: str
    city: str
    state: Optional[str] = None
    country: str = "India"
    phone: Optional[str] = None
    email: Optional[str] = None
    is_active: bool = True


class Location(BaseModel):
    id: str
    name: str
    address: str
    city: str
    state: Optional[str] = None
    country: str
    phone: Optional[str] = None
    email: Optional[str] = None
    is_active: bool = True
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None


class LocationUpdate(BaseModel):
    name: Optional[str] = None
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    country: Optional[str] = None
    phone: Optional[str] = None
    email: Optional[str] = None
    is_active: Optional[bool] = None


class MemberCreate(BaseModel):
    name: str
    phone: str
    email: Optional[str] = None
    membership_type: str = Field(default="monthly")
    start_date: date | None = None
    location_id: Optional[str] = None  # Will be set from user context if not provided


class Member(BaseModel):
    id: str
    name: str
    phone: str
    email: Optional[str] = None
    membership_type: str
    start_date: Optional[date] = None
    status: str = "active"
    location_id: Optional[str] = None


class BookingCreate(BaseModel):
    member_id: str
    service: str  # pt | massage | swimming | nutrition
    start_time: datetime
    end_time: datetime
    staff_id: Optional[str] = None
    location_id: Optional[str] = None  # Will be set from user context if not provided


class Booking(BaseModel):
    id: str
    member_id: str
    service: str
    start_time: datetime
    end_time: datetime
    status: str = "confirmed"
    staff_id: Optional[str] = None
    location_id: Optional[str] = None


class AttendanceEvent(BaseModel):
    member_id: str
    ts: datetime = Field(default_factory=datetime.utcnow)
    type: str = Field(default="checkin")  # checkin/checkout
    location_id: Optional[str] = None  # Will be set from user context if not provided


class FollowUpCreate(BaseModel):
    member_id: str
    counselor_id: str
    due_date: date
    comments: Optional[str] = None


class FreezeCreate(BaseModel):
    member_id: str
    start_date: date
    end_date: date
    reason_type: Optional[str] = None  # 'Medical Reason', 'Religious Rituals', 'Owner\'s Request', 'Other'
    reason: Optional[str] = None  # Detailed reason or sub-reason
    comments: Optional[str] = None
    document_url: Optional[str] = None


class ReferralCreate(BaseModel):
    referring_member_id: str
    referred_name: str
    referred_phone: str


class ReportFilter(BaseModel):
    from_date: Optional[date] = None
    to_date: Optional[date] = None
    plan: Optional[str] = None
    status: Optional[str] = None


class EnquiryCreate(BaseModel):
    # Basic Info
    name: str
    phone: str
    email: Optional[str] = None
    interest: Optional[str] = None  # plan/service interest
    source: Optional[str] = None  # walk-in, website, referral, ad, etc.
    assigned_counselor_id: Optional[str] = None
    
    # Extended Personal Information
    first_name: Optional[str] = None
    middle_name: Optional[str] = None
    surname: Optional[str] = None
    address: Optional[str] = None
    pin_code: Optional[str] = None
    date_of_birth: Optional[date] = None
    occupation: Optional[str] = None
    gender: Optional[str] = None
    marital_status: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None
    bmi: Optional[float] = None
    
    # Workout History
    workout_frequency: Optional[str] = None
    months_not_worked_out: Optional[int] = None
    current_member_status: Optional[str] = None
    current_club_name: Optional[str] = None
    
    # Fitness Goals
    fitness_goals: Optional[dict] = None
    other_fitness_goal: Optional[str] = None
    
    # Enquiry Source Details
    enquiry_source: Optional[dict] = None
    telemarketing_details: Optional[str] = None
    referred_by_member: Optional[str] = None
    referred_by_staff: Optional[str] = None
    other_source_details: Optional[str] = None
    
    # Medical Information
    medications: Optional[str] = None
    ailments: Optional[str] = None
    par_q_responses: Optional[dict] = None
    exercised_before: Optional[bool] = None
    purpose_of_joining: Optional[str] = None
    health_history: Optional[dict] = None
    
    # Vaccination
    vaccination_first: Optional[bool] = None
    vaccination_second: Optional[bool] = None
    vaccination_booster: Optional[bool] = None
    habits: Optional[str] = None
    other_medical_conditions: Optional[str] = None
    
    # Services & Consent
    services_interested: Optional[List[str]] = None
    consent_given: Optional[bool] = None
    attendant_name: Optional[str] = None
    member_signature: Optional[str] = None  # Base64 data URL or image URL
    
    # Membership Type Interested
    membership_type_interested: Optional[str] = None  # gold, platinum, diamond
    
    # Type & Priority
    enquiry_type: Optional[str] = None
    priority: Optional[str] = "medium"
    location_id: Optional[str] = None


class EnquiryUpdate(BaseModel):
    status: Optional[str] = None  # new, followup, converted, lost
    notes: Optional[str] = None
    assigned_counselor_id: Optional[str] = None
    followup_date: Optional[date] = None
    priority: Optional[str] = None
    
    # Allow updating any of the extended fields
    first_name: Optional[str] = None
    middle_name: Optional[str] = None
    surname: Optional[str] = None
    address: Optional[str] = None
    pin_code: Optional[str] = None
    date_of_birth: Optional[date] = None
    occupation: Optional[str] = None
    gender: Optional[str] = None
    marital_status: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None
    bmi: Optional[float] = None
    workout_frequency: Optional[str] = None
    fitness_goals: Optional[dict] = None
    health_history: Optional[dict] = None
    consent_given: Optional[bool] = None
    membership_type_interested: Optional[str] = None  # gold, platinum, diamond


# Back Office Schemas
class DailyFollowUp(BaseModel):
    member_id: str
    counselor_id: str
    reason: str
    due_date: date
    status: str = "pending"
    remarks: Optional[str] = None


class BirthdayAnniversary(BaseModel):
    member_id: str
    event_type: str  # birthday | anniversary
    event_date: date
    contacted: bool = False


# Cafe Schemas
class CafeMenu(BaseModel):
    name: str
    description: Optional[str] = None
    price: float
    category: str
    visible: bool = True
    image_url: Optional[str] = None  # Kept for backward compatibility
    images: Optional[List[str]] = None  # Array of image URLs for carousel
    nutrition_info: Optional[dict] = None


class CafeStock(BaseModel):
    item_name: str
    quantity: int
    unit: str
    reorder_level: int


class CafeOrder(BaseModel):
    member_id: str
    member_name: Optional[str] = None  # Store member name for quick access
    member_mobile: Optional[str] = None  # Store member mobile for quick access
    order_type: Optional[str] = "dine_in"  # "dine_in" or "take_away"
    items: List[dict]
    total_amount: float
    status: str = "pending"


# Nutrition Schemas
class NutritionPlan(BaseModel):
    member_id: str
    nutritionist_id: str
    plan_type: str
    location: str
    meals: List[dict]
    start_date: date
    end_date: date
    status: str = "pending_approval"
    approved: bool = False


class BCCounselling(BaseModel):
    member_id: str
    nutritionist_id: str
    bc_data: dict
    counselling_notes: str
    next_appointment: Optional[date] = None


class NutritionAppointment(BaseModel):
    member_id: str
    nutritionist_id: str
    appointment_date: datetime
    location: str
    status: str = "scheduled"
    notes: Optional[str] = None


class SupplementStock(BaseModel):
    name: str
    quantity: int
    price: float
    reorder_level: int


class SupplementSale(BaseModel):
    member_id: str
    supplement_id: str
    quantity: int
    total_price: float
