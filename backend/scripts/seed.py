"""
Seed Firestore with baseline roles, users (placeholders), members, bookings, and sample data.

Usage:
  python backend/scripts/seed.py
Requires GOOGLE_APPLICATION_CREDENTIALS or ADC.
"""

from datetime import datetime, timedelta, date
import random
import firebase_admin
from firebase_admin import credentials
from google.cloud import firestore


def init():
    if not getattr(firebase_admin, "_apps", None):
        try:
            firebase_admin.initialize_app()
        except Exception:
            cred = credentials.ApplicationDefault()
            firebase_admin.initialize_app(cred)


def seed():
    init()
    db = firestore.Client()

    # roles
    roles = ["admin", "trainer", "nutritionist", "member", "cafe", "frontdesk"]
    for r in roles:
        db.collection("roles").document(r).set({"name": r})

    # members
    members_ref = db.collection("members")
    for i in range(1, 21):
        m = {
            "name": f"Member {i}",
            "phone": f"+910000000{i:02d}",
            "email": f"member{i}@example.com",
            "membership_type": random.choice(["monthly", "quarterly", "yearly", "pt"]),
            "status": random.choice(["active", "frozen", "expired", "active", "active"]),
            "start_date": date.today().isoformat(),
            "last_attended": (datetime.utcnow() - timedelta(days=random.randint(0, 10))).isoformat(),
        }
        doc_ref = members_ref.document()
        doc_ref.set(m)

    member_ids = [d.id for d in members_ref.limit(20).stream()]

    # bookings
    for mid in member_ids:
        for _ in range(random.randint(1, 3)):
            st = datetime.utcnow() + timedelta(days=random.randint(0, 7))
            et = st + timedelta(hours=1)
            db.collection("bookings").add({
                "member_id": mid,
                "service": random.choice(["pt", "massage", "swimming", "nutrition"]),
                "start_time": st.isoformat(),
                "end_time": et.isoformat(),
                "status": "confirmed",
            })

    # enquiries
    for i in range(10):
        db.collection("enquiries").add({
            "name": f"Lead {i}",
            "phone": f"+91999999{i:03d}",
            "interest": random.choice(["monthly", "pt", "yearly"]),
            "source": random.choice(["walk-in", "website", "referral", "ad"]),
            "status": random.choice(["new", "followup", "converted", "lost"]),
        })

    # freezes
    for mid in member_ids[:5]:
        db.collection("freezes").add({
            "member_id": mid,
            "reason": random.choice(["medical", "travel", "exam"]),
            "start_date": date.today().isoformat(),
            "end_date": (date.today() + timedelta(days=14)).isoformat(),
            "status": random.choice(["pending", "active", "expired"]),
        })

    print("Seed completed")


if __name__ == "__main__":
    seed()


