"""
Employee Profile Router
Handles employee profile, documents, appreciation, and remarks
"""
from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Query
from typing import Optional, List
from pydantic import BaseModel
from datetime import datetime, date
import logging

from app.deps import get_current_user, get_location_filter
from app.services.supabase_client import get_supabase_client
from app.services.storage import upload_file, delete_file

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/employees", tags=["employees"])


# =====================================================
# PYDANTIC MODELS
# =====================================================

class EmployeeDocumentCreate(BaseModel):
    """Model for creating employee document"""
    employee_id: str
    document_type: str  # 'aadhar', 'pan', 'certificate', etc.
    document_name: str
    notes: Optional[str] = None


class EmployeeAppreciationCreate(BaseModel):
    """Model for creating employee appreciation"""
    employee_id: str
    appreciation_type: str  # 'award', 'recognition', 'bonus', etc.
    title: str
    description: Optional[str] = None
    amount: Optional[float] = None
    public: bool = True


class EmployeeRemarkCreate(BaseModel):
    """Model for creating employee remark"""
    employee_id: str
    remark_type: str  # 'positive', 'negative', 'neutral', 'warning', 'feedback'
    remark: str
    severity: Optional[str] = "low"  # 'low', 'medium', 'high', 'critical'
    is_private: bool = False
    action_required: bool = False


# =====================================================
# EMPLOYEE PROFILE ENDPOINTS
# =====================================================

@router.get("/{employee_id}/profile")
async def get_employee_profile(
    employee_id: str,
    user=Depends(get_current_user)
):
    """Get comprehensive employee profile"""
    try:
        supabase = get_supabase_client()
        
        # Get employee basic info
        employee_result = supabase.table("users")\
            .select("*")\
            .eq("id", employee_id)\
            .single()\
            .execute()
        
        if not employee_result.data:
            raise HTTPException(status_code=404, detail="Employee not found")
        
        employee = employee_result.data
        
        # Get document count
        docs_result = supabase.table("employee_documents")\
            .select("id", count="exact")\
            .eq("employee_id", employee_id)\
            .execute()
        
        # Get appreciation count
        appreciation_result = supabase.table("employee_appreciation")\
            .select("id", count="exact")\
            .eq("employee_id", employee_id)\
            .execute()
        
        # Get remark count
        remarks_result = supabase.table("employee_remarks")\
            .select("id", count="exact")\
            .eq("employee_id", employee_id)\
            .execute()
        
        # Get attendance summary (last 30 days)
        attendance_result = supabase.table("staff_attendance")\
            .select("*")\
            .eq("user_id", employee_id)\
            .gte("check_in", (datetime.now().replace(day=1)).isoformat())\
            .execute()
        
        attendance_days = len(attendance_result.data) if attendance_result.data else 0
        
        return {
            "ok": True,
            "employee": employee,
            "stats": {
                "document_count": docs_result.count or 0,
                "appreciation_count": appreciation_result.count or 0,
                "remark_count": remarks_result.count or 0,
                "attendance_days_this_month": attendance_days
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting employee profile: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{employee_id}/attendance-summary")
async def get_attendance_summary(
    employee_id: str,
    month: Optional[int] = None,
    year: Optional[int] = None,
    user=Depends(get_current_user)
):
    """Get employee attendance summary for a month"""
    try:
        supabase = get_supabase_client()
        
        # Default to current month
        if not month:
            month = datetime.now().month
        if not year:
            year = datetime.now().year
        
        # Get attendance records
        start_date = datetime(year, month, 1)
        if month == 12:
            end_date = datetime(year + 1, 1, 1)
        else:
            end_date = datetime(year, month + 1, 1)
        
        result = supabase.table("staff_attendance")\
            .select("*")\
            .eq("user_id", employee_id)\
            .gte("check_in", start_date.isoformat())\
            .lt("check_in", end_date.isoformat())\
            .order("check_in", desc=False)\
            .execute()
        
        attendance_records = result.data if result.data else []
        
        # Calculate statistics
        total_days = len(attendance_records)
        total_hours = 0
        late_count = 0
        
        for record in attendance_records:
            if record.get("check_out"):
                check_in = datetime.fromisoformat(record["check_in"].replace("Z", "+00:00"))
                check_out = datetime.fromisoformat(record["check_out"].replace("Z", "+00:00"))
                hours = (check_out - check_in).total_seconds() / 3600
                total_hours += hours
            
            # Check if late (after 9:30 AM)
            check_in_time = datetime.fromisoformat(record["check_in"].replace("Z", "+00:00")).time()
            if check_in_time.hour > 9 or (check_in_time.hour == 9 and check_in_time.minute > 30):
                late_count += 1
        
        return {
            "ok": True,
            "month": month,
            "year": year,
            "total_days": total_days,
            "total_hours": round(total_hours, 2),
            "average_hours_per_day": round(total_hours / total_days, 2) if total_days > 0 else 0,
            "late_count": late_count,
            "attendance_records": attendance_records
        }
        
    except Exception as e:
        logger.error(f"Error getting attendance summary: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE DOCUMENTS
# =====================================================

@router.get("/{employee_id}/documents")
async def get_employee_documents(
    employee_id: str,
    document_type: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get employee documents"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("employee_documents")\
            .select("*")\
            .eq("employee_id", employee_id)
        
        if document_type:
            query = query.eq("document_type", document_type)
        
        result = query.order("created_at", desc=True).execute()
        
        return {"ok": True, "documents": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting employee documents: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/{employee_id}/documents")
async def upload_employee_document(
    employee_id: str,
    document_type: str,
    document_name: str,
    file: UploadFile = File(...),
    notes: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Upload employee document"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        
        # Upload file to storage
        file_path = f"employee_documents/{employee_id}/{document_type}_{datetime.now().timestamp()}_{file.filename}"
        
        document_url = await upload_file(
            file=file,
            bucket="documents",
            file_path=file_path
        )
        
        # Create document record
        document_data = {
            "employee_id": employee_id,
            "document_type": document_type,
            "document_name": document_name,
            "document_url": document_url,
            "file_size": file.size if hasattr(file, 'size') else None,
            "mime_type": file.content_type,
            "uploaded_by": current_user_id,
            "notes": notes
        }
        
        result = supabase.table("employee_documents").insert(document_data).execute()
        
        return {"ok": True, "document": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error uploading employee document: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/documents/{document_id}")
async def delete_employee_document(
    document_id: str,
    user=Depends(get_current_user)
):
    """Delete employee document"""
    try:
        supabase = get_supabase_client()
        
        # Get document info
        doc_result = supabase.table("employee_documents")\
            .select("*")\
            .eq("id", document_id)\
            .single()\
            .execute()
        
        if not doc_result.data:
            raise HTTPException(status_code=404, detail="Document not found")
        
        document = doc_result.data
        
        # Delete from storage
        try:
            await delete_file(document["document_url"], bucket="documents")
        except:
            logger.warning(f"Failed to delete file from storage: {document['document_url']}")
        
        # Delete from database
        supabase.table("employee_documents").delete().eq("id", document_id).execute()
        
        return {"ok": True, "message": "Document deleted"}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error deleting employee document: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/documents/{document_id}/verify")
async def verify_employee_document(
    document_id: str,
    verified: bool = True,
    user=Depends(get_current_user)
):
    """Verify employee document"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        
        update_data = {
            "verified": verified,
            "verified_at": datetime.now().isoformat() if verified else None,
            "verified_by": current_user_id if verified else None
        }
        
        result = supabase.table("employee_documents")\
            .update(update_data)\
            .eq("id", document_id)\
            .execute()
        
        return {"ok": True, "message": "Document verification updated"}
        
    except Exception as e:
        logger.error(f"Error verifying document: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE APPRECIATION
# =====================================================

@router.get("/{employee_id}/appreciation")
async def get_employee_appreciation(
    employee_id: str,
    user=Depends(get_current_user)
):
    """Get employee appreciation records"""
    try:
        supabase = get_supabase_client()
        
        result = supabase.table("employee_appreciation")\
            .select("*, given_by_user:users!employee_appreciation_given_by_fkey(full_name)")\
            .eq("employee_id", employee_id)\
            .order("given_at", desc=True)\
            .execute()
        
        return {"ok": True, "appreciation": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting employee appreciation: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/{employee_id}/appreciation")
async def create_employee_appreciation(
    employee_id: str,
    appreciation: EmployeeAppreciationCreate,
    user=Depends(get_current_user)
):
    """Create employee appreciation record"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        
        appreciation_data = {
            "employee_id": employee_id,
            "appreciation_type": appreciation.appreciation_type,
            "title": appreciation.title,
            "description": appreciation.description,
            "amount": appreciation.amount,
            "given_by": current_user_id,
            "public": appreciation.public
        }
        
        result = supabase.table("employee_appreciation").insert(appreciation_data).execute()
        
        # Create notification for employee
        from app.services.notification_service import get_notification_service
        notification_service = get_notification_service()
        
        await notification_service.create_notification(
            user_id=employee_id,
            title="New Appreciation!",
            message=f"You received {appreciation.appreciation_type}: {appreciation.title}",
            notification_type_code="MEMBER_QUERY",  # Using generic type
            priority="medium",
            action_url=f"/profile/appreciation",
            channels=["app", "email"]
        )
        
        return {"ok": True, "appreciation": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating employee appreciation: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE REMARKS
# =====================================================

@router.get("/{employee_id}/remarks")
async def get_employee_remarks(
    employee_id: str,
    include_private: bool = False,
    user=Depends(get_current_user)
):
    """Get employee remarks"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        user_role = user.get("role")
        
        query = supabase.table("employee_remarks")\
            .select("*, created_by_user:users!employee_remarks_created_by_fkey(full_name)")\
            .eq("employee_id", employee_id)
        
        # Only show private remarks to admins or the remark creator
        if not include_private or user_role not in ["superadmin", "admin", "manager"]:
            query = query.eq("is_private", False)
        
        result = query.order("created_at", desc=True).execute()
        
        return {"ok": True, "remarks": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting employee remarks: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/{employee_id}/remarks")
async def create_employee_remark(
    employee_id: str,
    remark: EmployeeRemarkCreate,
    user=Depends(get_current_user)
):
    """Create employee remark"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        
        remark_data = {
            "employee_id": employee_id,
            "remark_type": remark.remark_type,
            "remark": remark.remark,
            "severity": remark.severity,
            "created_by": current_user_id,
            "is_private": remark.is_private,
            "action_required": remark.action_required
        }
        
        result = supabase.table("employee_remarks").insert(remark_data).execute()
        
        # Create notification for employee if not private
        if not remark.is_private:
            from app.services.notification_service import get_notification_service
            notification_service = get_notification_service()
            
            await notification_service.create_notification(
                user_id=employee_id,
                title="New Remark",
                message=f"New {remark.remark_type} remark added to your profile",
                notification_type_code="MEMBER_QUERY",
                priority="high" if remark.severity in ["high", "critical"] else "medium",
                action_url=f"/profile/remarks",
                channels=["app"]
            )
        
        return {"ok": True, "remark": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating employee remark: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/remarks/{remark_id}/action-taken")
async def mark_remark_action_taken(
    remark_id: str,
    action_notes: str,
    user=Depends(get_current_user)
):
    """Mark remark action as taken"""
    try:
        supabase = get_supabase_client()
        
        update_data = {
            "action_taken": True,
            "action_notes": action_notes
        }
        
        result = supabase.table("employee_remarks")\
            .update(update_data)\
            .eq("id", remark_id)\
            .execute()
        
        return {"ok": True, "message": "Action marked as taken"}
        
    except Exception as e:
        logger.error(f"Error marking action taken: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE PHOTO
# =====================================================

@router.post("/{employee_id}/photo")
async def upload_employee_photo(
    employee_id: str,
    file: UploadFile = File(...),
    user=Depends(get_current_user)
):
    """Upload employee photo"""
    try:
        supabase = get_supabase_client()
        
        # Validate file type
        if not file.content_type.startswith("image/"):
            raise HTTPException(status_code=400, detail="File must be an image")
        
        # Upload file to storage
        file_path = f"employee_photos/{employee_id}/photo_{datetime.now().timestamp()}.jpg"
        
        photo_url = await upload_file(
            file=file,
            bucket="photos",
            file_path=file_path
        )
        
        # Update user record
        result = supabase.table("users")\
            .update({"photo_url": photo_url})\
            .eq("id", employee_id)\
            .execute()
        
        return {"ok": True, "photo_url": photo_url}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error uploading employee photo: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE SALARY STRUCTURE
# =====================================================

@router.get("/{employee_id}/salary-structure")
async def get_salary_structure(
    employee_id: str,
    user=Depends(get_current_user)
):
    """Get employee salary structure"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        user_role = user.get("role")
        
        # Only allow employee to see their own salary or admin roles
        if employee_id != current_user_id and user_role not in ["superadmin", "admin", "manager", "accountant"]:
            raise HTTPException(status_code=403, detail="Not authorized")
        
        # Get latest salary record
        result = supabase.table("salary_records")\
            .select("*")\
            .eq("user_id", employee_id)\
            .order("effective_date", desc=True)\
            .limit(1)\
            .execute()
        
        if not result.data:
            return {"ok": True, "salary_structure": None}
        
        return {"ok": True, "salary_structure": result.data[0]}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting salary structure: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# EMPLOYEE SUMMARY VIEW
# =====================================================

@router.get("/summary")
async def get_employees_summary(
    location_id: Optional[str] = None,
    role: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get summary of all employees"""
    try:
        supabase = get_supabase_client()
        
        # Use the view created in schema
        query = supabase.from_("v_employee_profile_summary").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        if role:
            query = query.eq("role", role)
        
        result = query.execute()
        
        return {"ok": True, "employees": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting employees summary: {e}")
        raise HTTPException(status_code=500, detail=str(e))
