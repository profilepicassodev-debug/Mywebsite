from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/payments", tags=["payments"])


@router.get("")
async def list_payments(
    status: str = None,
    dateFrom: str = None,
    dateTo: str = None,
    memberId: str = None,
    member_id: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get all payments with optional filters"""
    location_filter = get_location_filter(user)
    where = []
    
    if status:
        where.append(("status", "==", status))
    # Support both memberId and member_id for compatibility
    member_filter = memberId or member_id
    if member_filter:
        where.append(("member_id", "==", member_filter))
    # Use explicit location_id if provided, otherwise use user's location
    location_to_filter = location_id or location_filter
    if location_to_filter:
        where.append(("location_id", "==", location_to_filter))
    
    payments = list_docs("payments", limit=2000, where=where or None)
    
    # Filter by date if provided
    if dateFrom or dateTo:
        filtered = []
        for p in payments:
            payment_date = p.get("payment_date") or p.get("created_at", "")
            if dateFrom and payment_date < dateFrom:
                continue
            if dateTo and payment_date > dateTo:
                continue
            filtered.append(p)
        payments = filtered
    
    return payments


@router.get("/stats")
async def get_payment_stats(
    dateFrom: str = None,
    dateTo: str = None,
    user=Depends(get_current_user)
):
    """Get payment statistics"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    
    payments = list_docs("payments", limit=5000, where=where)
    
    # Filter by date if provided
    if dateFrom or dateTo:
        filtered = []
        for p in payments:
            payment_date = p.get("payment_date") or p.get("created_at", "")
            if dateFrom and payment_date < dateFrom:
                continue
            if dateTo and payment_date > dateTo:
                continue
            filtered.append(p)
        payments = filtered
    
    completed = [p for p in payments if p.get("status") == "completed"]
    pending = [p for p in payments if p.get("status") == "pending"]
    
    total_revenue = sum(p.get("amount", 0) for p in completed)
    avg_payment = total_revenue / len(completed) if completed else 0
    
    return {
        "total_revenue": total_revenue,
        "pending_payments": len(pending),
        "completed_payments": len(completed),
        "average_payment": avg_payment,
        "total_transactions": len(payments)
    }


@router.get("/{payment_id}")
async def get_payment(payment_id: str, user=Depends(get_current_user)):
    """Get payment by ID"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    return payment


@router.post("")
async def create_payment(payload: dict, user=Depends(get_current_user)):
    """Create a new payment"""
    # Set location from user context if not provided
    if not payload.get("location_id"):
        user_role = (user.get("role") or "").lower()
        location_id = user.get("location_id")
        # Superadmin can set any location, others use their location
        if user_role not in ("superadmin", "super_admin") and location_id:
            payload["location_id"] = location_id
        elif user_role in ("superadmin", "super_admin") and not payload.get("location_id"):
            # Superadmin should provide location_id explicitly if needed
            pass
    
    # Ensure required fields
    if not payload.get("member_id"):
        raise HTTPException(status_code=400, detail="member_id is required")
    if not payload.get("amount"):
        raise HTTPException(status_code=400, detail="amount is required")
    
    # Convert amount to float if it's a string
    if isinstance(payload.get("amount"), str):
        try:
            payload["amount"] = float(payload["amount"])
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid amount format")
    
    payload["created_by"] = user.get("uid") or user.get("id") or user.get("userId")
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["status"] = payload.get("status", "completed")
    
    # Generate invoice number if not provided
    if not payload.get("invoice_number"):
        payload["invoice_number"] = f"INV-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}"
    
    payment_id = create_doc("payments", payload)
    return {"id": payment_id, "invoice_number": payload["invoice_number"]}


@router.patch("/{payment_id}")
async def update_payment(payment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a payment"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    payload["updated_at"] = datetime.utcnow().isoformat()
    payload["updated_by"] = user.get("uid")
    
    # If marking as completed, add transaction ID
    if payload.get("status") == "completed" and not payment.get("transaction_id"):
        payload["transaction_id"] = f"TXN-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}"
        payload["payment_date"] = datetime.utcnow().isoformat()
    
    update_doc("payments", payment_id, payload)
    return {"ok": True}


@router.delete("/{payment_id}")
async def delete_payment(payment_id: str, user=Depends(get_current_user)):
    """Delete a payment"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    if location_filter and payment.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied")
    
    delete_doc("payments", payment_id)
    return {"ok": True}


@router.post("/{payment_id}/refund")
async def refund_payment(payment_id: str, payload: dict, user=Depends(get_current_user)):
    """Refund a payment"""
    payment = get_doc("payments", payment_id)
    if not payment:
        raise HTTPException(status_code=404, detail="Payment not found")
    
    if payment.get("status") != "completed":
        raise HTTPException(status_code=400, detail="Can only refund completed payments")
    
    update_doc("payments", payment_id, {
        "status": "refunded",
        "refunded_at": datetime.utcnow().isoformat(),
        "refunded_by": user.get("uid"),
        "refund_reason": payload.get("reason", ""),
        "refund_amount": payload.get("amount", payment.get("amount"))
    })
    
    return {"ok": True}
