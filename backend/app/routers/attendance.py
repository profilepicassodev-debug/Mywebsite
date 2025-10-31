from datetime import datetime, timedelta
from fastapi import APIRouter, Depends
from app.models.schemas import AttendanceEvent, FollowUpCreate
from app.services.firestore import create_doc, list_docs, update_doc
from app.deps import get_current_user


router = APIRouter(prefix="/attendance", tags=["attendance"])


@router.post("/event")
async def post_event(evt: AttendanceEvent, user=Depends(get_current_user)):
    data = evt.model_dump()
    create_doc("attendance", data)
    # keep last_attended on member
    update_doc("members", evt.member_id, {"last_attended": evt.ts.isoformat()})
    return {"ok": True}


@router.get("/absent")
async def list_absent(days: int = 3, limit: int = 200, user=Depends(get_current_user)):
    threshold = (datetime.utcnow() - timedelta(days=days)).isoformat()
    # Firestore can't compare missing fields; clients should backfill last_attended
    members = list_docs("members", limit=limit)
    absent = [m for m in members if m.get("last_attended", "1970-01-01T00:00:00Z") < threshold]
    return absent


@router.post("/followups")
async def create_followup(f: FollowUpCreate, user=Depends(get_current_user)):
    data = f.model_dump()
    data.update({"status": "pending", "created_by": user.get("uid")})
    fid = create_doc("followups", data)
    return {"id": fid}


