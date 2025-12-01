from io import StringIO
import csv
from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from app.models.schemas import EnquiryCreate, EnquiryUpdate
from app.services.firestore import create_doc, list_docs, update_doc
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
    data.update({"status": "new", "created_by": user.get("uid")})
    eid = create_doc("enquiries", data)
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
    update_doc("enquiries", enquiry_id, payload.model_dump(exclude_none=True))
    return {"ok": True}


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


