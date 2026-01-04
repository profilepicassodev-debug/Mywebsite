"""
Configuration API endpoints for dynamic system configurations
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Dict, Any, Optional
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/configuration", tags=["configuration"])


@router.get("/class-types")
async def get_class_types(
    is_active: Optional[bool] = Query(None, description="Filter by active status"),
    user=Depends(get_current_user)
):
    """Get all class types"""
    try:
        supabase = get_client()
        
        query = supabase.table("class_types").select("*")
        
        if is_active is not None:
            query = query.eq("is_active", is_active)
        
        result = query.order("display_order", desc=False).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching class types: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch class types: {str(e)}")


@router.post("/class-types")
async def create_class_type(
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Create a new class type (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can create class types")
        
        supabase = get_client()
        
        result = supabase.table("class_types").insert(data).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error creating class type: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to create class type: {str(e)}")


@router.patch("/class-types/{class_type_id}")
async def update_class_type(
    class_type_id: str,
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Update a class type (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can update class types")
        
        supabase = get_client()
        
        result = supabase.table("class_types").update(data).eq("id", class_type_id).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error updating class type: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to update class type: {str(e)}")


@router.delete("/class-types/{class_type_id}")
async def delete_class_type(
    class_type_id: str,
    user=Depends(get_current_user)
):
    """Delete a class type (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can delete class types")
        
        supabase = get_client()
        
        # Soft delete by setting is_active to false
        result = supabase.table("class_types").update({"is_active": False}).eq("id", class_type_id).execute()
        
        return {"ok": True}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error deleting class type: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to delete class type: {str(e)}")


@router.get("/checklist-templates")
async def get_checklist_templates(
    template_type: Optional[str] = Query(None, description="Filter by template type"),
    location_id: Optional[str] = Query(None, description="Filter by location"),
    user=Depends(get_current_user)
):
    """Get all checklist templates"""
    try:
        supabase = get_client()
        
        # Get location filter from user if not provided
        location_filter = get_location_filter(user)
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("checklist_templates").select("*").eq("is_active", True)
        
        if template_type:
            query = query.eq("template_type", template_type)
        
        # Filter by location (include null for global templates)
        if final_location:
            query = query.or_(f"location_id.eq.{final_location},location_id.is.null")
        
        result = query.order("created_at", desc=False).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching checklist templates: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch checklist templates: {str(e)}")


@router.post("/checklist-templates")
async def create_checklist_template(
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Create a new checklist template (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can create checklist templates")
        
        supabase = get_client()
        
        # Add created_by
        data["created_by"] = user.get("id")
        
        result = supabase.table("checklist_templates").insert(data).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error creating checklist template: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to create checklist template: {str(e)}")


@router.patch("/checklist-templates/{template_id}")
async def update_checklist_template(
    template_id: str,
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Update a checklist template (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can update checklist templates")
        
        supabase = get_client()
        
        result = supabase.table("checklist_templates").update(data).eq("id", template_id).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error updating checklist template: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to update checklist template: {str(e)}")


@router.delete("/checklist-templates/{template_id}")
async def delete_checklist_template(
    template_id: str,
    user=Depends(get_current_user)
):
    """Delete a checklist template (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can delete checklist templates")
        
        supabase = get_client()
        
        # Soft delete by setting is_active to false
        result = supabase.table("checklist_templates").update({"is_active": False}).eq("id", template_id).execute()
        
        return {"ok": True}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error deleting checklist template: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to delete checklist template: {str(e)}")


@router.get("/payment-methods")
async def get_payment_methods(
    is_active: Optional[bool] = Query(None, description="Filter by active status"),
    user=Depends(get_current_user)
):
    """Get all payment methods"""
    try:
        supabase = get_client()
        
        query = supabase.table("payment_methods").select("*")
        
        if is_active is not None:
            query = query.eq("is_active", is_active)
        
        result = query.order("display_order", desc=False).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching payment methods: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch payment methods: {str(e)}")


@router.post("/payment-methods")
async def create_payment_method(
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Create a new payment method (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can create payment methods")
        
        supabase = get_client()
        
        result = supabase.table("payment_methods").insert(data).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error creating payment method: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to create payment method: {str(e)}")


@router.patch("/payment-methods/{method_id}")
async def update_payment_method(
    method_id: str,
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Update a payment method (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can update payment methods")
        
        supabase = get_client()
        
        result = supabase.table("payment_methods").update(data).eq("id", method_id).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error updating payment method: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to update payment method: {str(e)}")


@router.delete("/payment-methods/{method_id}")
async def delete_payment_method(
    method_id: str,
    user=Depends(get_current_user)
):
    """Delete a payment method (admin only)"""
    try:
        # Check if user is admin
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can delete payment methods")
        
        supabase = get_client()
        
        # Soft delete by setting is_active to false
        result = supabase.table("payment_methods").update({"is_active": False}).eq("id", method_id).execute()
        
        return {"ok": True}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error deleting payment method: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to delete payment method: {str(e)}")

