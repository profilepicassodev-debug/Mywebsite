"""
InBody Reports API
Generate, download, and share InBody reports
"""
from fastapi import APIRouter, Depends, HTTPException, Response
from fastapi.responses import FileResponse, StreamingResponse
from typing import Optional
import logging
from datetime import datetime
from app.services.supabase_client import get_client
from app.deps import get_current_user

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/inbody/reports", tags=["inbody"])


@router.post("/{measurement_id}/generate")
async def generate_report(
    measurement_id: str,
    report_type: str = "standard",
    user=Depends(get_current_user)
):
    """
    Generate InBody report PDF for a measurement
    TODO: Implement PDF generation using InBody data
    """
    supabase = get_client()
    
    # Get measurement
    measurement_result = supabase.table("inbody_measurements").select("*").eq("id", measurement_id).execute()
    if not measurement_result.data or len(measurement_result.data) == 0:
        raise HTTPException(status_code=404, detail="Measurement not found")
    
    measurement = measurement_result.data[0]
    
    # TODO: Generate PDF report from measurement data
    # For now, return placeholder
    report_data = {
        "measurement_id": measurement_id,
        "report_type": report_type,
        "file_url": f"/reports/inbody/{measurement_id}.pdf",  # Placeholder
        "file_name": f"InBody_Report_{measurement_id}.pdf",
        "generated_by": user.get("id"),
        "generated_at": datetime.utcnow().isoformat()
    }
    
    # Save report record
    result = supabase.table("inbody_reports").insert({
        **report_data,
        "member_id": measurement.get("member_id")
    }).execute()
    
    if result.data and len(result.data) > 0:
        # Update measurement
        supabase.table("inbody_measurements").update({
            "report_generated": True,
            "report_url": report_data["file_url"]
        }).eq("id", measurement_id).execute()
        
        return result.data[0]
    
    raise HTTPException(status_code=400, detail="Failed to generate report")


@router.get("/{report_id}/download")
async def download_report(
    report_id: str,
    user=Depends(get_current_user)
):
    """Download InBody report PDF"""
    supabase = get_client()
    
    # Get report
    report_result = supabase.table("inbody_reports").select("*").eq("id", report_id).execute()
    if not report_result.data or len(report_result.data) == 0:
        raise HTTPException(status_code=404, detail="Report not found")
    
    report = report_result.data[0]
    
    # Update download count
    supabase.table("inbody_reports").update({
        "download_count": (report.get("download_count") or 0) + 1,
        "last_downloaded_at": datetime.utcnow().isoformat()
    }).eq("id", report_id).execute()
    
    # If file_url is a full URL, redirect to it
    file_url = report.get("file_url")
    if file_url and (file_url.startswith("http://") or file_url.startswith("https://")):
        from fastapi.responses import RedirectResponse
        return RedirectResponse(url=file_url)
    
    # TODO: If file is stored locally, return FileResponse
    # For now, return JSON with file info
    return {"file_url": file_url, "file_name": report.get("file_name")}


@router.post("/{report_id}/share")
async def share_report(
    report_id: str,
    share_data: dict,
    user=Depends(get_current_user)
):
    """Share InBody report with member"""
    supabase = get_client()
    
    # Update report sharing status
    update_data = {
        "shared_with_member": share_data.get("share_with_member", True),
        "shared_at": datetime.utcnow().isoformat() if share_data.get("share_with_member") else None
    }
    
    result = supabase.table("inbody_reports").update(update_data).eq("id", report_id).execute()
    
    if result.data and len(result.data) > 0:
        # Also update measurement
        measurement_id = result.data[0].get("measurement_id")
        if measurement_id:
            supabase.table("inbody_measurements").update({
                "shared_with_member": share_data.get("share_with_member", True),
                "shared_at": update_data["shared_at"]
            }).eq("id", measurement_id).execute()
        
        return result.data[0]
    
    raise HTTPException(status_code=400, detail="Failed to update report sharing")
