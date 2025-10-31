from __future__ import annotations

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime, date


class MemberCreate(BaseModel):
    name: str
    phone: str
    email: Optional[str] = None
    membership_type: str = Field(default="monthly")
    start_date: date | None = None


class Member(BaseModel):
    id: str
    name: str
    phone: str
    email: Optional[str] = None
    membership_type: str
    start_date: Optional[date] = None
    status: str = "active"


class BookingCreate(BaseModel):
    member_id: str
    service: str  # pt | massage | swimming | nutrition
    start_time: datetime
    end_time: datetime
    staff_id: Optional[str] = None


class Booking(BaseModel):
    id: str
    member_id: str
    service: str
    start_time: datetime
    end_time: datetime
    status: str = "confirmed"
    staff_id: Optional[str] = None


class AttendanceEvent(BaseModel):
    member_id: str
    ts: datetime = Field(default_factory=datetime.utcnow)
    type: str = Field(default="checkin")  # checkin/checkout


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

