from datetime import datetime, timedelta, date
from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import DailyFollowUp, SwimmingTask, BirthdayAnniversary
from app.services.firestore import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/back_office", tags=["back_office"])


@router.get("/thumb_attendance")
async def get_thumb_attendance(user=Depends(get_current_user)):
    """Get attendance data from thumb device integration"""
    attendance = list_docs("attendance", limit=500)
    return attendance


@router.post("/daily_followup")
async def create_daily_followup(payload: DailyFollowUp, user=Depends(get_current_user)):
    """Create daily follow-up task"""
    data = payload.model_dump()
    data.update({"created_by": user.get("uid"), "created_at": datetime.utcnow().isoformat()})
    followup_id = create_doc("daily_followups", data)
    return {"id": followup_id}


@router.get("/daily_followup")
async def list_daily_followups(status: str = None, user=Depends(get_current_user)):
    """List daily follow-ups"""
    where = [("status", "==", status)] if status else None
    return list_docs("daily_followups", limit=500, where=where)


@router.patch("/daily_followup/{followup_id}")
async def update_daily_followup(followup_id: str, payload: dict, user=Depends(get_current_user)):
    """Update daily follow-up"""
    update_doc("daily_followups", followup_id, payload)
    return {"ok": True}


@router.get("/absent_members")
async def get_absent_members(days: int = 3, user=Depends(get_current_user)):
    """Get members absent for specified days"""
    threshold = (datetime.utcnow() - timedelta(days=days)).isoformat()
    members = list_docs("members", limit=2000)
    absent = [m for m in members if m.get("last_attended", "1970-01-01T00:00:00Z") < threshold]
    return absent


@router.post("/swimming_tasks")
async def create_swimming_task(payload: SwimmingTask, user=Depends(get_current_user)):
    """Create swimming task"""
    data = payload.model_dump()
    data.update({"created_by": user.get("uid")})
    task_id = create_doc("swimming_tasks", data)
    return {"id": task_id}


@router.get("/swimming_tasks")
async def list_swimming_tasks(status: str = None, user=Depends(get_current_user)):
    """List swimming tasks"""
    where = [("status", "==", status)] if status else None
    return list_docs("swimming_tasks", limit=500, where=where)


@router.patch("/swimming_tasks/{task_id}")
async def update_swimming_task(task_id: str, payload: dict, user=Depends(get_current_user)):
    """Update swimming task"""
    update_doc("swimming_tasks", task_id, payload)
    return {"ok": True}


@router.get("/birthdays_anniversaries")
async def get_birthdays_anniversaries(days_ahead: int = 7, user=Depends(get_current_user)):
    """Get upcoming birthdays and anniversaries"""
    members = list_docs("members", limit=2000)
    today = datetime.utcnow().date()
    upcoming = []
    
    for member in members:
        if member.get("birthday"):
            bday = datetime.fromisoformat(member["birthday"]).date()
            days_until = (bday.replace(year=today.year) - today).days
            if 0 <= days_until <= days_ahead:
                upcoming.append({
                    **member,
                    "event_type": "birthday",
                    "days_until": days_until
                })
        
        if member.get("anniversary"):
            anniv = datetime.fromisoformat(member["anniversary"]).date()
            days_until = (anniv.replace(year=today.year) - today).days
            if 0 <= days_until <= days_ahead:
                upcoming.append({
                    **member,
                    "event_type": "anniversary",
                    "days_until": days_until
                })
    
    return sorted(upcoming, key=lambda x: x["days_until"])
