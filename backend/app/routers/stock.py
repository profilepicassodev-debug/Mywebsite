"""
Stock Management Router
Handles all stock categories: gym, nutricare, housekeeping, machines, cafe
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from pydantic import BaseModel
from datetime import datetime, date
import logging

from app.deps import get_current_user, get_location_filter
from app.services.supabase_client import get_supabase_client

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/stock", tags=["stock"])


# =====================================================
# PYDANTIC MODELS
# =====================================================

class StockCategoryCreate(BaseModel):
    """Model for creating stock category"""
    name: str
    description: Optional[str] = None
    icon: Optional[str] = None
    color: Optional[str] = None


class NutricareStockCreate(BaseModel):
    """Model for creating nutricare stock item"""
    item_name: str
    item_code: Optional[str] = None
    description: Optional[str] = None
    unit: str = "pieces"
    current_quantity: int = 0
    minimum_quantity: int = 0
    maximum_quantity: Optional[int] = None
    unit_price: Optional[float] = None
    supplier: Optional[str] = None
    expiry_date: Optional[date] = None


class HousekeepingStockCreate(BaseModel):
    """Model for creating housekeeping stock item"""
    item_name: str
    item_code: Optional[str] = None
    description: Optional[str] = None
    unit: str = "pieces"
    current_quantity: int = 0
    minimum_quantity: int = 0
    maximum_quantity: Optional[int] = None
    unit_price: Optional[float] = None
    supplier: Optional[str] = None


class MachineStockCreate(BaseModel):
    """Model for creating machine/equipment stock item"""
    equipment_name: str
    equipment_code: Optional[str] = None
    brand: Optional[str] = None
    model: Optional[str] = None
    serial_number: Optional[str] = None
    purchase_date: Optional[date] = None
    purchase_price: Optional[float] = None
    warranty_expiry_date: Optional[date] = None
    condition: str = "good"
    maintenance_schedule: Optional[str] = "monthly"
    assigned_to: Optional[str] = None


class MaintenanceLogCreate(BaseModel):
    """Model for creating maintenance log"""
    machine_id: str
    maintenance_type: str  # 'routine', 'repair', 'inspection', 'emergency'
    description: Optional[str] = None
    cost: Optional[float] = None
    parts_replaced: Optional[str] = None
    next_maintenance_date: Optional[date] = None
    notes: Optional[str] = None


# =====================================================
# STOCK CATEGORIES
# =====================================================

@router.get("/categories")
async def get_stock_categories(
    location_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get all stock categories"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("stock_categories").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        result = query.eq("is_active", True).order("name").execute()
        
        return {"ok": True, "categories": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting stock categories: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/categories")
async def create_stock_category(
    category: StockCategoryCreate,
    user=Depends(get_current_user)
):
    """Create stock category"""
    try:
        supabase = get_supabase_client()
        location_id = get_location_filter(user)
        
        category_data = {
            **category.dict(),
            "location_id": location_id
        }
        
        result = supabase.table("stock_categories").insert(category_data).execute()
        
        return {"ok": True, "category": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating stock category: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# CONSOLIDATED STOCK VIEW
# =====================================================

@router.get("/all")
async def get_all_stock(
    location_id: Optional[str] = None,
    low_stock_only: bool = False,
    user=Depends(get_current_user)
):
    """Get consolidated view of all stock (for Accountant)"""
    try:
        supabase = get_supabase_client()
        
        # Use the view created in schema
        query = supabase.from_("v_all_stock_consolidated").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        if low_stock_only:
            # Get from low stock view instead
            query = supabase.from_("v_low_stock_alert").select("*")
            if location_id:
                query = query.eq("location_id", location_id)
        
        result = query.execute()
        
        # Group by stock type
        stock_by_type = {}
        for item in result.data if result.data else []:
            stock_type = item.get("stock_type")
            if stock_type not in stock_by_type:
                stock_by_type[stock_type] = []
            stock_by_type[stock_type].append(item)
        
        return {
            "ok": True,
            "stock_by_type": stock_by_type,
            "total_items": len(result.data) if result.data else 0
        }
        
    except Exception as e:
        logger.error(f"Error getting all stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/low-stock-alert")
async def get_low_stock_alert(
    location_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get low stock alerts across all categories"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.from_("v_low_stock_alert").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        result = query.execute()
        
        return {
            "ok": True,
            "low_stock_items": result.data if result.data else [],
            "count": len(result.data) if result.data else 0
        }
        
    except Exception as e:
        logger.error(f"Error getting low stock alert: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# NUTRICARE STOCK
# =====================================================

@router.get("/nutricare")
async def get_nutricare_stock(
    location_id: Optional[str] = None,
    low_stock_only: bool = False,
    user=Depends(get_current_user)
):
    """Get nutricare stock"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("nutricare_stock").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        if low_stock_only:
            query = query.filter("current_quantity", "lte", "minimum_quantity")
        
        result = query.eq("is_active", True).order("item_name").execute()
        
        return {"ok": True, "stock": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting nutricare stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/nutricare")
async def create_nutricare_stock(
    stock: NutricareStockCreate,
    user=Depends(get_current_user)
):
    """Create nutricare stock item"""
    try:
        supabase = get_supabase_client()
        location_id = get_location_filter(user)
        
        stock_data = {
            **stock.dict(),
            "location_id": location_id
        }
        
        result = supabase.table("nutricare_stock").insert(stock_data).execute()
        
        return {"ok": True, "stock": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating nutricare stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/nutricare/{stock_id}")
async def update_nutricare_stock(
    stock_id: str,
    quantity_change: int,
    notes: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Update nutricare stock quantity"""
    try:
        supabase = get_supabase_client()
        
        # Get current stock
        stock_result = supabase.table("nutricare_stock")\
            .select("*")\
            .eq("id", stock_id)\
            .single()\
            .execute()
        
        if not stock_result.data:
            raise HTTPException(status_code=404, detail="Stock not found")
        
        current_stock = stock_result.data
        new_quantity = current_stock["current_quantity"] + quantity_change
        
        if new_quantity < 0:
            raise HTTPException(status_code=400, detail="Insufficient stock")
        
        # Update stock
        update_data = {
            "current_quantity": new_quantity,
            "last_restocked_date": datetime.now().date().isoformat() if quantity_change > 0 else current_stock.get("last_restocked_date")
        }
        
        result = supabase.table("nutricare_stock")\
            .update(update_data)\
            .eq("id", stock_id)\
            .execute()
        
        # Check if low stock and create notification
        if new_quantity <= current_stock["minimum_quantity"]:
            from app.services.notification_service import get_notification_service
            notification_service = get_notification_service()
            
            # Get accountant users
            accountants = supabase.table("users")\
                .select("id")\
                .eq("role", "accountant")\
                .eq("location_id", current_stock.get("location_id"))\
                .execute()
            
            for accountant in accountants.data if accountants.data else []:
                await notification_service.create_notification(
                    user_id=accountant["id"],
                    title="Low Nutricare Stock Alert",
                    message=f"{current_stock['item_name']} is running low. Current: {new_quantity}, Minimum: {current_stock['minimum_quantity']}",
                    notification_type_code="MEMBER_QUERY",
                    priority="high",
                    action_url=f"/stock/nutricare",
                    channels=["app", "email"]
                )
        
        return {"ok": True, "stock": result.data[0] if result.data else None}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating nutricare stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# HOUSEKEEPING STOCK
# =====================================================

@router.get("/housekeeping")
async def get_housekeeping_stock(
    location_id: Optional[str] = None,
    low_stock_only: bool = False,
    user=Depends(get_current_user)
):
    """Get housekeeping stock"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("housekeeping_stock").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        if low_stock_only:
            query = query.filter("current_quantity", "lte", "minimum_quantity")
        
        result = query.eq("is_active", True).order("item_name").execute()
        
        return {"ok": True, "stock": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting housekeeping stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/housekeeping")
async def create_housekeeping_stock(
    stock: HousekeepingStockCreate,
    user=Depends(get_current_user)
):
    """Create housekeeping stock item"""
    try:
        supabase = get_supabase_client()
        location_id = get_location_filter(user)
        
        stock_data = {
            **stock.dict(),
            "location_id": location_id
        }
        
        result = supabase.table("housekeeping_stock").insert(stock_data).execute()
        
        return {"ok": True, "stock": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating housekeeping stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/housekeeping/{stock_id}")
async def update_housekeeping_stock(
    stock_id: str,
    quantity_change: int,
    notes: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Update housekeeping stock quantity"""
    try:
        supabase = get_supabase_client()
        
        # Get current stock
        stock_result = supabase.table("housekeeping_stock")\
            .select("*")\
            .eq("id", stock_id)\
            .single()\
            .execute()
        
        if not stock_result.data:
            raise HTTPException(status_code=404, detail="Stock not found")
        
        current_stock = stock_result.data
        new_quantity = current_stock["current_quantity"] + quantity_change
        
        if new_quantity < 0:
            raise HTTPException(status_code=400, detail="Insufficient stock")
        
        # Update stock
        update_data = {
            "current_quantity": new_quantity,
            "last_restocked_date": datetime.now().date().isoformat() if quantity_change > 0 else current_stock.get("last_restocked_date")
        }
        
        result = supabase.table("housekeeping_stock")\
            .update(update_data)\
            .eq("id", stock_id)\
            .execute()
        
        return {"ok": True, "stock": result.data[0] if result.data else None}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating housekeeping stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# MACHINE/EQUIPMENT STOCK
# =====================================================

@router.get("/machines")
async def get_machine_stock(
    location_id: Optional[str] = None,
    condition: Optional[str] = None,
    maintenance_due: bool = False,
    user=Depends(get_current_user)
):
    """Get machine/equipment stock"""
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("machine_stock").select("*")
        
        if location_id:
            query = query.eq("location_id", location_id)
        
        if condition:
            query = query.eq("condition", condition)
        
        if maintenance_due:
            query = query.lte("next_maintenance_date", datetime.now().date().isoformat())
        
        result = query.eq("is_active", True).order("equipment_name").execute()
        
        return {"ok": True, "machines": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting machine stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/machines")
async def create_machine_stock(
    machine: MachineStockCreate,
    user=Depends(get_current_user)
):
    """Create machine/equipment stock item"""
    try:
        supabase = get_supabase_client()
        location_id = get_location_filter(user)
        
        machine_data = {
            **machine.dict(),
            "location_id": location_id
        }
        
        result = supabase.table("machine_stock").insert(machine_data).execute()
        
        return {"ok": True, "machine": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating machine stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/machines/{machine_id}")
async def update_machine_stock(
    machine_id: str,
    condition: Optional[str] = None,
    next_maintenance_date: Optional[date] = None,
    notes: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Update machine/equipment stock"""
    try:
        supabase = get_supabase_client()
        
        update_data = {}
        if condition:
            update_data["condition"] = condition
        if next_maintenance_date:
            update_data["next_maintenance_date"] = next_maintenance_date.isoformat()
        if notes:
            update_data["maintenance_notes"] = notes
        
        result = supabase.table("machine_stock")\
            .update(update_data)\
            .eq("id", machine_id)\
            .execute()
        
        return {"ok": True, "machine": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error updating machine stock: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# MACHINE MAINTENANCE LOG
# =====================================================

@router.get("/machines/{machine_id}/maintenance-log")
async def get_maintenance_log(
    machine_id: str,
    user=Depends(get_current_user)
):
    """Get maintenance log for a machine"""
    try:
        supabase = get_supabase_client()
        
        result = supabase.table("machine_maintenance_log")\
            .select("*, performed_by_user:users!machine_maintenance_log_performed_by_fkey(full_name)")\
            .eq("machine_id", machine_id)\
            .order("performed_at", desc=True)\
            .execute()
        
        return {"ok": True, "maintenance_log": result.data if result.data else []}
        
    except Exception as e:
        logger.error(f"Error getting maintenance log: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/machines/{machine_id}/maintenance-log")
async def create_maintenance_log(
    machine_id: str,
    log: MaintenanceLogCreate,
    user=Depends(get_current_user)
):
    """Create maintenance log entry"""
    try:
        supabase = get_supabase_client()
        current_user_id = user.get("userId") or user.get("id")
        location_id = get_location_filter(user)
        
        log_data = {
            "machine_id": machine_id,
            "maintenance_type": log.maintenance_type,
            "description": log.description,
            "performed_by": current_user_id,
            "cost": log.cost,
            "parts_replaced": log.parts_replaced,
            "next_maintenance_date": log.next_maintenance_date.isoformat() if log.next_maintenance_date else None,
            "notes": log.notes,
            "location_id": location_id
        }
        
        result = supabase.table("machine_maintenance_log").insert(log_data).execute()
        
        # Update machine's last and next maintenance dates
        update_data = {
            "last_maintenance_date": datetime.now().date().isoformat()
        }
        if log.next_maintenance_date:
            update_data["next_maintenance_date"] = log.next_maintenance_date.isoformat()
        
        supabase.table("machine_stock")\
            .update(update_data)\
            .eq("id", machine_id)\
            .execute()
        
        return {"ok": True, "log": result.data[0] if result.data else None}
        
    except Exception as e:
        logger.error(f"Error creating maintenance log: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# STOCK REPORTS
# =====================================================

@router.get("/reports/summary")
async def get_stock_summary(
    location_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get stock summary report"""
    try:
        supabase = get_supabase_client()
        
        # Get counts for each stock type
        gym_count = supabase.table("gym_stock")\
            .select("id", count="exact")\
            .eq("is_active", True)
        if location_id:
            gym_count = gym_count.eq("location_id", location_id)
        gym_result = gym_count.execute()
        
        nutricare_count = supabase.table("nutricare_stock")\
            .select("id", count="exact")\
            .eq("is_active", True)
        if location_id:
            nutricare_count = nutricare_count.eq("location_id", location_id)
        nutricare_result = nutricare_count.execute()
        
        housekeeping_count = supabase.table("housekeeping_stock")\
            .select("id", count="exact")\
            .eq("is_active", True)
        if location_id:
            housekeeping_count = housekeeping_count.eq("location_id", location_id)
        housekeeping_result = housekeeping_count.execute()
        
        machine_count = supabase.table("machine_stock")\
            .select("id", count="exact")\
            .eq("is_active", True)
        if location_id:
            machine_count = machine_count.eq("location_id", location_id)
        machine_result = machine_count.execute()
        
        cafe_count = supabase.table("cafe_stock")\
            .select("id", count="exact")\
            .eq("is_active", True)
        if location_id:
            cafe_count = cafe_count.eq("location_id", location_id)
        cafe_result = cafe_count.execute()
        
        # Get low stock counts
        low_stock_query = supabase.from_("v_low_stock_alert").select("stock_type", count="exact")
        if location_id:
            low_stock_query = low_stock_query.eq("location_id", location_id)
        low_stock_result = low_stock_query.execute()
        
        return {
            "ok": True,
            "summary": {
                "gym_stock": gym_result.count or 0,
                "nutricare_stock": nutricare_result.count or 0,
                "housekeeping_stock": housekeeping_result.count or 0,
                "machine_stock": machine_result.count or 0,
                "cafe_stock": cafe_result.count or 0,
                "total_items": (gym_result.count or 0) + (nutricare_result.count or 0) + (housekeeping_result.count or 0) + (machine_result.count or 0) + (cafe_result.count or 0),
                "low_stock_items": low_stock_result.count or 0
            }
        }
        
    except Exception as e:
        logger.error(f"Error getting stock summary: {e}")
        raise HTTPException(status_code=500, detail=str(e))
