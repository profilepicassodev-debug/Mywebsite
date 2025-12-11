from io import StringIO
import csv
from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from app.models.schemas import EnquiryCreate, EnquiryUpdate
from app.services.supabase import create_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter
from fastapi import HTTPException


router = APIRouter(prefix="/enquiries", tags=["enquiries"])


@router.post("")
async def create_enquiry(payload: EnquiryCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    # Track which front desk user created this enquiry
    user_id = user.get("userId") or user.get("id")
    data.update({"status": "new", "created_by": user_id})
    eid = create_doc("enquiries", data)
    
    # If it's a phone enquiry, create phone enquiry transfer tracking
    if data.get("enquiry_type") == "phone":
        from app.services.supabase_client import get_client
        from datetime import datetime
        from app.services.automation_service import get_current_shift
        
        supabase = get_client()
        current_shift = get_current_shift()
        
        transfer_data = {
            "enquiry_id": eid,
            "received_by": user_id,
            "received_shift": current_shift,
            "received_at": datetime.utcnow().isoformat(),
            "status": "pending"
        }
        supabase.table("phone_enquiry_transfers").insert(transfer_data).execute()
    
    return {"id": eid}


@router.get("")
async def list_enquiries(status: str | None = None, counselor_id: str | None = None, limit: int = 500, user=Depends(get_current_user)):
    where = []
    if status:
        where.append(("status", "==", status))
    if counselor_id:
        where.append(("assigned_counselor_id", "==", counselor_id))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("enquiries", limit=limit, where=where or None)


@router.patch("/{enquiry_id}")
async def update_enquiry(enquiry_id: str, payload: EnquiryUpdate, user=Depends(get_current_user)):
    update_data = payload.model_dump(exclude_none=True)
    update_doc("enquiries", enquiry_id, update_data)
    
    # If status is updated to "visited" or "converted", trigger shift transfer check
    if update_data.get("status") in ["visited", "converted"]:
        from app.services.supabase_client import get_client
        from datetime import datetime
        from app.services.automation_service import transfer_phone_enquiry_to_shift
        
        supabase = get_client()
        
        # Check if this is a phone enquiry
        enquiry_result = supabase.table("enquiries").select("enquiry_type, created_at").eq("id", enquiry_id).execute()
        if enquiry_result.data and enquiry_result.data[0].get("enquiry_type") == "phone":
            visited_at = datetime.utcnow()
            await transfer_phone_enquiry_to_shift(enquiry_id, visited_at)
    
    return {"ok": True}


@router.post("/{enquiry_id}/mark_visited")
async def mark_enquiry_visited(enquiry_id: str, user=Depends(get_current_user)):
    """Mark enquiry as visited and trigger shift transfer if needed"""
    from app.services.supabase_client import get_client
    from datetime import datetime
    from app.services.automation_service import transfer_phone_enquiry_to_shift
    
    supabase = get_client()
    
    # Update enquiry status
    supabase.table("enquiries").update({
        "status": "visited",
        "updated_at": datetime.utcnow().isoformat()
    }).eq("id", enquiry_id).execute()
    
    # Check if this is a phone enquiry and trigger transfer
    enquiry_result = supabase.table("enquiries").select("enquiry_type").eq("id", enquiry_id).execute()
    if enquiry_result.data and enquiry_result.data[0].get("enquiry_type") == "phone":
        visited_at = datetime.utcnow()
        transfer_result = await transfer_phone_enquiry_to_shift(enquiry_id, visited_at)
        return {
            "ok": True,
            "message": "Enquiry marked as visited",
            "transfer": transfer_result
        }
    
    return {"ok": True, "message": "Enquiry marked as visited"}


@router.get("/export.csv")
async def export_enquiries_csv(status: str | None = None, user=Depends(get_current_user)):
    rows = list_enquiries.__wrapped__(status=status, counselor_id=None, limit=2000, user=user)  # type: ignore
    rows = rows if isinstance(rows, list) else []
    if not rows:
        rows = []
    headers = [
        "id",
        "name",
        "phone",
        "email",
        "interest",
        "source",
        "status",
        "assigned_counselor_id",
    ]
    buffer = StringIO()
    writer = csv.DictWriter(buffer, fieldnames=headers)
    writer.writeheader()
    for r in rows:
        writer.writerow({k: r.get(k, "") for k in headers})
    buffer.seek(0)
    return StreamingResponse(buffer, media_type="text/csv", headers={"Content-Disposition": "attachment; filename=enquiries.csv"})


