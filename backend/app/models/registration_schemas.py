from datetime import date
from typing import Optional, List, Literal
from pydantic import BaseModel, Field, EmailStr, validator
from enum import Enum

class Gender(str, Enum):
    MALE = "male"
    FEMALE = "female"
    OTHER = "other"
    PREFER_NOT_TO_SAY = "prefer_not_to_say"

class PaymentPlan(str, Enum):
    MONTHLY = "monthly"
    QUARTERLY = "quarterly"
    YEARLY = "yearly"

class PaymentMethod(str, Enum):
    CREDIT_CARD = "credit_card"
    DEBIT_CARD = "debit_card"
    UPI = "upi"
    NET_BANKING = "net_banking"
    CASH = "cash"

class WorkoutFrequency(str, Enum):
    ONE_TO_TWO = "1-2"
    THREE_TO_FOUR = "3-4"
    FIVE_PLUS = "5+"
    DAILY = "daily"

class WorkoutExperience(str, Enum):
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    ADVANCED = "advanced"
    ATHLETE = "athlete"

class EmergencyContact(BaseModel):
    name: str
    phone: str
    relationship: str

class Address(BaseModel):
    street: str
    city: str
    state: str
    zip_code: str
    country: str = "India"

class MedicalInfo(BaseModel):
    has_medical_condition: bool = False
    medical_conditions: Optional[str] = None
    medications: Optional[str] = None
    injuries: Optional[str] = None
    allergies: Optional[str] = None

class FitnessInfo(BaseModel):
    goals: str
    frequency: WorkoutFrequency
    experience: WorkoutExperience
    preferred_workout_times: Optional[List[str]] = None
    interests: Optional[List[str]] = None

class MemberRegistration(BaseModel):
    # Personal Information
    first_name: str
    last_name: str
    email: EmailStr
    phone: str
    date_of_birth: date
    gender: Gender
    address: Address
    emergency_contact: EmergencyContact
    
    # Membership Information
    membership_plan: str
    payment_plan: PaymentPlan
    payment_method: PaymentMethod
    start_date: date
    amount: float
    referral_code: Optional[str] = None
    
    # Health & Fitness
    medical_info: MedicalInfo
    fitness_info: FitnessInfo
    
    # Terms & Conditions
    terms_accepted: bool = Field(..., description="Must accept terms and conditions")
    marketing_consent: bool = False
    
    # System fields
    registration_date: date = Field(default_factory=date.today)
    status: str = "active"
    
    @validator('terms_accepted')
    def must_accept_terms(cls, v):
        if not v:
            raise ValueError('You must accept the terms and conditions')
        return v
    
    @validator('date_of_birth')
    def validate_age(cls, v):
        today = date.today()
        age = today.year - v.year - ((today.month, today.day) < (v.month, v.day))
        if age < 16:
            raise ValueError('Member must be at least 16 years old')
        if age > 100:
            raise ValueError('Please verify the date of birth')
        return v

class RegistrationResponse(BaseModel):
    member_id: str
    full_name: str
    email: str
    membership_plan: str
    start_date: date
    amount_paid: float
    payment_status: str
    next_steps: List[str]
