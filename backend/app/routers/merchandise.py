from datetime import datetime
from fastapi import APIRouter, Depends, Query
from app.services.supabase import create_doc, list_docs, update_doc, delete_doc, get_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/merchandise", tags=["merchandise"])

@router.get("/products")
async def get_products(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("merchandise", limit=500, where=where)

@router.post("/products")
async def create_product(payload: dict, user=Depends(get_current_user)):
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            from fastapi import HTTPException
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    # Map stock_quantity to quantity (database uses 'quantity')
    if "stock_quantity" in payload:
        payload["quantity"] = payload.pop("stock_quantity")
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["created_by"] = user.get("uid") or user.get("id")
    product_id = create_doc("merchandise", payload)
    return {"id": product_id}

@router.patch("/products/{product_id}")
async def update_product(product_id: str, payload: dict, user=Depends(get_current_user)):
    # Map stock_quantity to quantity (database uses 'quantity')
    if "stock_quantity" in payload:
        payload["quantity"] = payload.pop("stock_quantity")
    update_doc("merchandise", product_id, payload)
    return {"ok": True}

@router.delete("/products/{product_id}")
async def delete_product(product_id: str, user=Depends(get_current_user)):
    delete_doc("merchandise", product_id)
    return {"ok": True}

@router.get("/sales")
async def get_sales(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    user=Depends(get_current_user)
):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("merchandise_sales", limit=500, where=where)

@router.post("/sale")
async def record_sale(payload: dict, user=Depends(get_current_user)):
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            from fastapi import HTTPException
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    # Map product_id to merchandise_id if needed (database uses 'merchandise_id')
    if "product_id" in payload and "merchandise_id" not in payload:
        payload["merchandise_id"] = payload.pop("product_id")
    
    payload["sold_by"] = user.get("uid") or user.get("id")
    payload["sold_at"] = datetime.utcnow().isoformat()
    payload["created_at"] = datetime.utcnow().isoformat()
    sale_id = create_doc("merchandise_sales", payload)
    
    # Update inventory (database uses 'quantity' not 'stock_quantity')
    merchandise_id = payload.get("merchandise_id")
    if merchandise_id:
        product = get_doc("merchandise", merchandise_id)
        if product:
            current_qty = product.get("quantity", 0) or product.get("stock_quantity", 0)
            new_qty = current_qty - payload.get("quantity", 0)
            update_doc("merchandise", merchandise_id, {"quantity": max(0, new_qty)})
    
    return {"id": sale_id}

@router.get("/inventory")
async def get_inventory(user=Depends(get_current_user)):
    products = list_docs("merchandise", limit=500)
    return products
