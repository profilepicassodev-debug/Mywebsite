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
    reason: str
    start_date: date
    end_date: date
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
    name: str
    phone: str
    email: Optional[str] = None
    interest: Optional[str] = None  # plan/service interest
    source: Optional[str] = None  # walk-in, website, referral, ad, etc.
    assigned_counselor_id: Optional[str] = None


class EnquiryUpdate(BaseModel):
    status: Optional[str] = None  # new, followup, converted, lost
    notes: Optional[str] = None
    assigned_counselor_id: Optional[str] = None
    followup_date: Optional[date] = None


# Back Office Schemas
class DailyFollowUp(BaseModel):
    member_id: str
    counselor_id: str
    reason: str
    due_date: date
    status: str = "pending"
    remarks: Optional[str] = None


class SwimmingTask(BaseModel):
    member_id: str
    task_type: str
    scheduled_date: date
    status: str = "pending"
    notes: Optional[str] = None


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
    nutrition_info: Optional[dict] = None


class CafeStock(BaseModel):
    item_name: str
    quantity: int
    unit: str
    reorder_level: int


class StaffAttendance(BaseModel):
    staff_id: str
    date: date
    shift_start: str
    shift_end: str
    status: str = "present"


class CafeOrder(BaseModel):
    member_id: str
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
