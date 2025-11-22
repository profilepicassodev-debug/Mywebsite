from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user

router = APIRouter(prefix="/floor_supervisor", tags=["floor_supervisor"])

@router.get("/leave_applications")
async def get_leave_applications_for_approval(status: str = None, user=Depends(get_current_user)):
    """Get leave applications pending first-level approval (Floor Supervisor)"""
    where = [("status", "==", "pending"), ("first_approval", "==", False)] if not status else [("status", "==", status)]
    leaves = list_docs("trainer_leave", limit=500, where=where)
    return leaves

@router.patch("/leave_applications/{leave_id}/approve")
async def approve_leave_first_level(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """First-level approval by Floor Supervisor"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    update_data = {
        "first_approval": True,
        "first_approved_by": user.get("uid"),
        "first_approved_at": datetime.utcnow().isoformat(),
        "first_approval_reason": payload.get("approval_reason", ""),
        "status": "pending"  # Still needs second approval from club manager
    }
    
    if payload.get("rejection_reason"):
        update_data.update({
            "first_approval": False,
            "status": "rejected",
            "rejection_reason": payload.get("rejection_reason")
        })
    
    update_doc("trainer_leave", leave_id, update_data)
    return {"ok": True}

@router.get("/trainers")
async def get_trainers(user=Depends(get_current_user)):
    """Get all trainers under floor supervisor"""
    # Get all staff with trainer role
    staff = list_docs("staff", limit=500, where=[("role", "==", "trainer")])
    return staff

@router.get("/reports")
async def get_floor_supervisor_reports(user=Depends(get_current_user)):
    """Get floor supervisor reports"""
    leaves = list_docs("trainer_leave", limit=500)
    return {
        "total_leaves": len(leaves),
        "pending_approvals": len([l for l in leaves if l.get("status") == "pending" and not l.get("first_approval")]),
        "approved_today": len([l for l in leaves if l.get("first_approved_at", "").startswith(datetime.utcnow().date().isoformat())])
    }

