from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user

router = APIRouter(prefix="/front_desk", tags=["front_desk"])

@router.get("/counsellor_profile")
async def get_counsellor_profile(user=Depends(get_current_user)):
    profile = get_doc("counsellor_profiles", user.get("uid"))
    if not profile:
        return {"uid": user.get("uid")}
    return profile

@router.patch("/counsellor_profile")
async def update_counsellor_profile(payload: dict, user=Depends(get_current_user)):
    uid = user.get("uid")
    existing = get_doc("counsellor_profiles", uid)
    if existing:
        update_doc("counsellor_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("counsellor_profiles", payload, doc_id=uid)
    return {"ok": True}

@router.post("/enquiry/initial_call")
async def create_initial_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    call_id = create_doc("enquiry_calls", {
        "enquiry_id": enquiry_id,
        "call_type": "initial",
        "notes": notes,
        "called_by": user.get("uid"),
        "called_at": datetime.utcnow().isoformat()
    })
    return {"id": call_id}

@router.post("/enquiry/followup_call")
async def create_followup_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    call_id = create_doc("enquiry_calls", {
        "enquiry_id": enquiry_id,
        "call_type": "followup",
        "notes": notes,
        "called_by": user.get("uid"),
        "called_at": datetime.utcnow().isoformat()
    })
    return {"id": call_id}

@router.get("/enquiry/followup_due")
async def get_followup_due(user=Depends(get_current_user)):
    enquiries = list_docs("enquiries", limit=500, where=[("status", "==", "followup")])
    return enquiries

@router.get("/new_member_checklist")
async def get_new_member_checklist(user=Depends(get_current_user)):
    return list_docs("new_member_checklist", limit=500)

@router.post("/new_member_checklist")
async def create_new_member_checklist(payload: dict, user=Depends(get_current_user)):
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("new_member_checklist", payload)
    return {"id": checklist_id}

@router.get("/bonus_calls")
async def get_bonus_calls(user=Depends(get_current_user)):
    return list_docs("bonus_calls", limit=500)

@router.post("/bonus_calls")
async def create_bonus_call(payload: dict, user=Depends(get_current_user)):
    payload["called_by"] = user.get("uid")
    payload["called_at"] = datetime.utcnow().isoformat()
    call_id = create_doc("bonus_calls", payload)
    return {"id": call_id}

@router.post("/whatsapp/birthday")
async def send_birthday_wish(member_id: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "birthday",
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.post("/whatsapp/anniversary")
async def send_anniversary_wish(member_id: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "anniversary",
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.post("/whatsapp/festival")
async def send_festival_wish(member_id: str, festival_name: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "festival",
        "festival_name": festival_name,
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.get("/call_assignments")
async def get_call_assignments(user=Depends(get_current_user)):
    """Get call assignments for front desk staff"""
    return list_docs("call_assignments", limit=500)

@router.post("/call_assignments")
async def create_call_assignment(payload: dict, user=Depends(get_current_user)):
    """Assign follow-up call to front desk staff"""
    payload["assigned_by"] = user.get("uid")
    payload["assigned_at"] = datetime.utcnow().isoformat()
    payload["status"] = "pending"
    assignment_id = create_doc("call_assignments", payload)
    return {"id": assignment_id}

@router.patch("/call_assignments/{assignment_id}")
async def update_call_assignment(assignment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update call assignment status"""
    update_doc("call_assignments", assignment_id, payload)
    return {"ok": True}
