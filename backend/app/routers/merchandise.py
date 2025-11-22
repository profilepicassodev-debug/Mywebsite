from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, list_docs, update_doc, get_doc
from app.deps import get_current_user

router = APIRouter(prefix="/merchandise", tags=["merchandise"])

@router.get("/products")
async def get_products(user=Depends(get_current_user)):
    return list_docs("merchandise", limit=500)

@router.post("/products")
async def create_product(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    product_id = create_doc("merchandise", payload)
    return {"id": product_id}

@router.patch("/products/{product_id}")
async def update_product(product_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("merchandise", product_id, payload)
    return {"ok": True}

@router.post("/sale")
async def record_sale(payload: dict, user=Depends(get_current_user)):
    payload["sold_by"] = user.get("uid")
    payload["sold_at"] = datetime.utcnow().isoformat()
    sale_id = create_doc("merchandise_sales", payload)
    
    # Update inventory
    product = get_doc("merchandise", payload["product_id"])
    if product:
        new_qty = product.get("stock_quantity", 0) - payload.get("quantity", 0)
        update_doc("merchandise", payload["product_id"], {"stock_quantity": new_qty})
    
    return {"id": sale_id}

@router.get("/inventory")
async def get_inventory(user=Depends(get_current_user)):
    products = list_docs("merchandise", limit=500)
    return products
