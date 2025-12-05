"""
Seed Supabase database with baseline data.

Usage:
  python backend/scripts/seed.py

Requires SUPABASE_URL and SUPABASE_ANON_KEY environment variables.
"""
import sys
import os
from datetime import datetime, timedelta, date
import random

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.supabase import create_doc, list_docs


def seed():
    print("🌱 Starting database seed...")

    # Create sample members
    print("Creating sample members...")
    member_ids = []
    for i in range(1, 11):
        member_data = {
            "first_name": f"Member",
            "last_name": f"{i}",
            "phone": f"+910000000{i:02d}",
            "email": f"member{i}@example.com",
            "membership_plan": random.choice(["basic", "standard", "premium"]),
            "membership_status": random.choice(["active", "active", "active", "frozen", "expired"]),
            "start_date": date.today().isoformat(),
            "status": "active",
            "created_at": datetime.utcnow().isoformat(),
        }
        try:
            member_id = create_doc("members", member_data)
            member_ids.append(member_id)
            print(f"  ✓ Created member: {member_data['email']}")
        except Exception as e:
            print(f"  ✗ Error creating member {i}: {e}")

    # Create sample bookings
    print("\nCreating sample bookings...")
    for mid in member_ids[:5]:
        for _ in range(random.randint(1, 3)):
            booking_date = date.today() + timedelta(days=random.randint(0, 7))
            booking_data = {
                "member_id": mid,
                "service_type": random.choice(["pt", "massage", "swimming", "nutrition"]),
                "date": booking_date.isoformat(),
                "time_slot": random.choice(["09:00", "10:00", "11:00", "14:00", "15:00"]),
                "status": "confirmed",
                "created_at": datetime.utcnow().isoformat(),
            }
            try:
                create_doc("bookings", booking_data)
            except Exception as e:
                print(f"  ✗ Error creating booking: {e}")

    print("  ✓ Created sample bookings")

    # Create sample enquiries
    print("\nCreating sample enquiries...")
    for i in range(5):
        enquiry_data = {
            "name": f"Lead {i+1}",
            "phone": f"+91999999{i:03d}",
            "email": f"lead{i+1}@example.com",
            "interest": random.choice(["basic", "standard", "premium", "pt"]),
            "source": random.choice(["walk-in", "website", "referral", "social_media"]),
            "status": random.choice(["new", "followup", "converted", "lost"]),
            "created_at": datetime.utcnow().isoformat(),
        }
        try:
            create_doc("enquiries", enquiry_data)
        except Exception as e:
            print(f"  ✗ Error creating enquiry: {e}")

    print("  ✓ Created sample enquiries")

    print("\n✅ Seed completed successfully!")


if __name__ == "__main__":
    seed()
