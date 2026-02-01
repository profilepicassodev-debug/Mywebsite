from datetime import datetime, date
from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import CafeMenu, CafeStock, CafeOrder
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter
import random

router = APIRouter(prefix="/cafe", tags=["cafe"])


@router.get("/menu")
async def get_menu(visible_only: bool = False, user=Depends(get_current_user)):
    """Get cafe menu items"""
    try:
        where = []
        if visible_only:
            where.append(("is_available", "==", True))
        location_filter = get_location_filter(user)
        if location_filter:
            where.append(("location_id", "==", location_filter))
        menu_items = list_docs("cafe_menu", limit=500, where=where or None)
        # Map 'is_available' from database to 'visible' for API response
        mapped_items = []
        for item in menu_items:
            mapped_item = dict(item)  # Create a copy to avoid mutation issues
            if "is_available" in mapped_item:
                mapped_item["visible"] = mapped_item["is_available"]
                del mapped_item["is_available"]
            # Ensure visible field exists even if is_available doesn't
            if "visible" not in mapped_item:
                mapped_item["visible"] = True
            # Ensure images array is present (backward compatibility: use image_url if images doesn't exist)
            if "images" not in mapped_item or not mapped_item.get("images"):
                if "image_url" in mapped_item and mapped_item["image_url"]:
                    mapped_item["images"] = [mapped_item["image_url"]]
                else:
                    mapped_item["images"] = []
            # Ensure images is a list
            if not isinstance(mapped_item.get("images"), list):
                mapped_item["images"] = []
            mapped_items.append(mapped_item)
        return mapped_items
    except Exception as e:
        logger.error(f"Error fetching cafe menu: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch menu items: {str(e)}")


@router.post("/menu")
async def create_menu_item(payload: CafeMenu, user=Depends(get_current_user)):
    """Create new menu item"""
    data = payload.model_dump(exclude_none=True)
    # Map 'visible' from model to 'is_available' for database
    if "visible" in data:
        data["is_available"] = data.pop("visible")
    # Ensure images is properly formatted (list of strings)
    if "images" in data and data["images"] is not None:
        if not isinstance(data["images"], list):
            data["images"] = [data["images"]] if data["images"] else []
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"created_at": datetime.utcnow().isoformat()})
    menu_id = create_doc("cafe_menu", data)
    return {"id": menu_id}


@router.patch("/menu/{menu_id}")
async def update_menu_item(menu_id: str, payload: dict, user=Depends(get_current_user)):
    """Update menu item visibility and details"""
    data = dict(payload)  # Create a copy to avoid mutation
    # Map 'visible' from model to 'is_available' for database
    if "visible" in data:
        data["is_available"] = data.pop("visible")
    # Ensure price is a float if provided
    if "price" in data and data["price"]:
        try:
            data["price"] = float(data["price"])
        except (ValueError, TypeError):
            pass
    # Ensure images is properly formatted (list of strings)
    if "images" in data and data["images"] is not None:
        if not isinstance(data["images"], list):
            data["images"] = [data["images"]] if data["images"] else []
    update_doc("cafe_menu", menu_id, data)
    return {"ok": True}


@router.delete("/menu/{menu_id}")
async def delete_menu_item(menu_id: str, user=Depends(get_current_user)):
    """Delete menu item"""
    delete_doc("cafe_menu", menu_id)
    return {"ok": True}


@router.get("/stock")
async def get_stock(low_stock: bool = False, user=Depends(get_current_user)):
    """Get cafe stock items"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    stock_items = list_docs("cafe_stock", limit=500, where=where)
    # Map min_quantity to reorder_level for API response
    mapped_items = []
    for item in stock_items:
        mapped_item = dict(item)
        if "min_quantity" in mapped_item:
            mapped_item["reorder_level"] = mapped_item.pop("min_quantity")
        elif "reorder_level" not in mapped_item:
            mapped_item["reorder_level"] = 10  # default
        mapped_items.append(mapped_item)
    stock_items = mapped_items
    if low_stock:
        stock_items = [s for s in stock_items if s.get("quantity", 0) <= s.get("reorder_level", 0)]
    return stock_items


@router.post("/stock")
async def add_stock(payload: CafeStock, user=Depends(get_current_user)):
    """Add stock item"""
    data = payload.model_dump()
    # Map reorder_level to min_quantity for database compatibility
    if "reorder_level" in data:
        data["min_quantity"] = data.pop("reorder_level")
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") not in ["superadmin", "super_admin"]:
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"last_updated": datetime.utcnow().isoformat()})
    stock_id = create_doc("cafe_stock", data)
    return {"id": stock_id}


@router.patch("/stock/{stock_id}")
async def update_stock(stock_id: str, payload: dict, user=Depends(get_current_user)):
    """Update stock item"""
    # Map reorder_level to min_quantity for database compatibility
    if "reorder_level" in payload:
        payload["min_quantity"] = payload.pop("reorder_level")
    payload["last_updated"] = datetime.utcnow().isoformat()
    update_doc("cafe_stock", stock_id, payload)
    return {"ok": True}


@router.delete("/stock/{stock_id}")
async def delete_stock(stock_id: str, user=Depends(get_current_user)):
    """Delete stock item"""
    delete_doc("cafe_stock", stock_id)
    return {"ok": True}


@router.get("/stock/reports")
async def get_stock_reports(
    period: str = "monthly",  # monthly, yearly
    year: int = None,
    month: int = None,
    user=Depends(get_current_user)
):
    """Generate stock reports"""
    import calendar
    
    location_filter = get_location_filter(user)
    
    # Determine date range
    now = datetime.now()
    if year is None:
        year = now.year
    if month is None:
        month = now.month
    
    if period == "monthly":
        start_date = datetime(year, month, 1)
        end_date = datetime(year, month, calendar.monthrange(year, month)[1], 23, 59, 59)
        date_label = f"{start_date.strftime('%B')} {year}"
    elif period == "yearly":
        start_date = datetime(year, 1, 1)
        end_date = datetime(year, 12, 31, 23, 59, 59)
        date_label = f"{year}"
    else:
        raise HTTPException(status_code=400, detail="Invalid period. Use 'monthly' or 'yearly'")
    
    # Get stock items for the location
    where = [("location_id", "==", location_filter)] if location_filter else None
    stock_items = list_docs("cafe_stock", limit=500, where=where)
    
    # Get stock checkouts within date range
    checkout_where = [
        ("timestamp", ">=", start_date.isoformat()),
        ("timestamp", "<=", end_date.isoformat())
    ]
    if location_filter:
        # Filter checkouts by location through stock items
        stock_ids = [item["id"] for item in stock_items]
        checkouts = list_docs("cafe_stock_checkouts", limit=1000, where=checkout_where)
        checkouts = [c for c in checkouts if c.get("stock_id") in stock_ids]
    else:
        checkouts = list_docs("cafe_stock_checkouts", limit=1000, where=checkout_where)
    
    # Calculate statistics
    total_items = len(stock_items)
    low_stock_items = [s for s in stock_items if s.get("quantity", 0) <= s.get("min_quantity", 10)]
    total_checkouts = len(checkouts)
    total_quantity_checked_out = sum(c.get("quantity", 0) for c in checkouts)
    
    # Group checkouts by stock item
    checkout_by_item = {}
    for checkout in checkouts:
        stock_id = checkout.get("stock_id")
        if stock_id not in checkout_by_item:
            checkout_by_item[stock_id] = 0
        checkout_by_item[stock_id] += checkout.get("quantity", 0)
    
    # Prepare report data - map min_quantity to reorder_level
    report_items = []
    for item in stock_items:
        item_id = item.get("id")
        checked_out_qty = checkout_by_item.get(item_id, 0)
        min_qty = item.get("min_quantity", 10)
        current_qty = item.get("quantity", 0)
        report_items.append({
            "item_id": item_id,
            "item_name": item.get("item_name"),
            "category": item.get("category"),
            "current_quantity": current_qty,
            "min_quantity": min_qty,
            "reorder_level": min_qty,  # For API compatibility
            "unit": item.get("unit"),
            "quantity_checked_out": checked_out_qty,
            "is_low_stock": current_qty <= min_qty
        })
    
    return {
        "period": period,
        "date_label": date_label,
        "start_date": start_date.isoformat(),
        "end_date": end_date.isoformat(),
        "summary": {
            "total_items": total_items,
            "low_stock_items": len(low_stock_items),
            "total_checkouts": total_checkouts,
            "total_quantity_checked_out": total_quantity_checked_out
        },
        "items": report_items
    }


@router.post("/stock/checkout")
async def checkout_stock(stock_id: str, quantity: int, user=Depends(get_current_user)):
    """Checkout stock item"""
    stock = get_doc("cafe_stock", stock_id)
    if not stock:
        raise HTTPException(status_code=404, detail="Stock item not found")
    
    current_qty = stock.get("quantity", 0)
    if current_qty < quantity:
        raise HTTPException(status_code=400, detail="Insufficient stock")
    
    new_qty = current_qty - quantity
    update_doc("cafe_stock", stock_id, {
        "quantity": new_qty,
        "last_updated": datetime.utcnow().isoformat()
    })
    
    # Log checkout
    create_doc("cafe_stock_checkouts", {
        "stock_id": stock_id,
        "quantity": quantity,
        "checked_out_by": user.get("uid"),
        "timestamp": datetime.utcnow().isoformat()
    })
    
    return {"ok": True, "new_quantity": new_qty}


@router.get("/orders")
async def get_orders(status: str = None, user=Depends(get_current_user)):
    """Get cafe orders"""
    where = []
    if status:
        where.append(("status", "==", status))
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    orders = list_docs("cafe_orders", limit=500, where=where or None)
    
    # Populate member_name for orders that don't have it
    for order in orders:
        if not order.get("member_name") and order.get("member_id"):
            try:
                member = get_doc("members", order["member_id"])
                if member:
                    member_name = member.get("full_name") or member.get("name") or f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                    if member_name:
                        # Update the order in database for future queries
                        try:
                            update_doc("cafe_orders", order["id"], {"member_name": member_name})
                        except Exception:
                            pass
                        # Update in current response
                        order["member_name"] = member_name
            except Exception:
                pass
    
    return orders


@router.post("/orders")
async def create_order(payload: CafeOrder, user=Depends(get_current_user)):
    """Create cafe order"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        data = payload.model_dump()
        # Set location_id from user context if not provided
        if not data.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
            elif user.get("role") != "superadmin":
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Ensure member_name and member_mobile are set if not provided (fetch from member if needed)
        if data.get("member_id"):
            try:
                member = get_doc("members", data["member_id"])
                if member:
                    # Set member_name if not provided
                    if not data.get("member_name"):
                        member_name = member.get("full_name") or member.get("name") or f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                        if member_name:
                            data["member_name"] = member_name
                    # Set member_mobile if not provided
                    if not data.get("member_mobile"):
                        member_mobile = member.get("phone") or member.get("mobile") or member.get("phone_number")
                        if member_mobile:
                            data["member_mobile"] = member_mobile
            except Exception as e:
                logger.warning(f"Could not fetch member details for member_id {data.get('member_id')}: {str(e)}")
                # Continue without member_name/member_mobile if fetch fails
        
        data.update({"created_at": datetime.utcnow().isoformat()})
        
        order_id = create_doc("cafe_orders", data)
        
        # Create notifications for creator, admin, and superadmin
        try:
            from app.services.notification_helper import create_notifications_for_creator_and_admins
            user_id = user.get("userId") or user.get("id")
            member_name = data.get("member_name", "Guest")
            order_total = data.get("total", 0)
            
            # Determine action URL based on user role
            action_url = None
            if user.get("role") in ["admin", "superadmin", "super_admin"]:
                action_url = "/cafe/orders"
            elif user.get("role") == "cafe":
                action_url = "/cafe"
            
            # Create notifications for cafe staff, admins, and superadmin (NOT for members)
            # Members don't need notification when they place order - they already see confirmation
            from app.services.notification_helper import create_broadcast_notification, create_notifications_for_location_admins
            
            # Check if the creator is a member (not staff/admin)
            user_role = user.get("role", "").lower()
            is_member_order = user_role in ["member", "member_user"]
            
            # Notify all cafe staff for this location
            create_broadcast_notification(
                title="New Cafe Order Created",
                body=f"New order from {member_name} - Total: ₹{order_total}",
                notification_type="info",
                location_id=data.get("location_id"),
                roles=["cafe"],
                action_url=action_url or "/cafe",
                related_entity_type="cafe_order",
                related_entity_id=order_id,
                member_id=data.get("member_id")
            )
            
            # Notify location admins and superadmin (but NOT the member who created the order)
            if is_member_order:
                # If member created order, notify admins/superadmin for this location
                create_notifications_for_location_admins(
                    title="New Cafe Order Created",
                    body=f"New order from {member_name} - Total: ₹{order_total}",
                    location_id=data.get("location_id"),
                    notification_type="info",
                    member_id=data.get("member_id"),
                    action_url=action_url or "/cafe/orders",
                    related_entity_type="cafe_order",
                    related_entity_id=order_id
                )
                
                # Also notify ALL superadmins (regardless of location)
                from app.services.notification_helper import create_broadcast_notification
                create_broadcast_notification(
                    title="New Cafe Order Created",
                    body=f"New order from {member_name} at {location_id or 'Unknown Location'} - Total: ₹{order_total}",
                    notification_type="info",
                    location_id=None,  # None to notify all superadmins
                    roles=["superadmin", "super_admin"],
                    action_url=action_url or "/cafe/orders",
                    related_entity_type="cafe_order",
                    related_entity_id=order_id,
                    member_id=data.get("member_id")
                )
            else:
                # If staff/admin created order for member, use creator_and_admins
                create_notifications_for_creator_and_admins(
                    creator_id=user_id,
                    title="New Cafe Order Created",
                    body=f"New order from {member_name} - Total: ₹{order_total}",
                    notification_type="info",
                    location_id=data.get("location_id"),
                    action_url=action_url,
                    related_entity_type="cafe_order",
                    related_entity_id=order_id,
                    member_id=data.get("member_id")
                )
        except Exception as notif_error:
            # Don't fail order creation if notification fails
            import logging
            logger = logging.getLogger(__name__)
            logger.warning(f"Failed to create notification for cafe order {order_id}: {str(notif_error)}")
        
        return {"id": order_id}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating cafe order: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to create order: {str(e)}")


@router.patch("/orders/{order_id}")
async def update_order(order_id: str, payload: dict, user=Depends(get_current_user)):
    """Update order status"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Check if order exists and user has access
        order = get_doc("cafe_orders", order_id)
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")
        
        # Check location access (unless superadmin)
        location_filter = get_location_filter(user)
        if location_filter and order.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this order")
        
        # Get old status before update
        old_status = order.get("status", "pending")
        new_status = payload.get("status")
        
        # Update the order
        update_doc("cafe_orders", order_id, payload)
        logger.info(f"Order {order_id} updated by user {user.get('userId') or user.get('id')}")
        
        # Send notification to member if status changed
        if new_status and new_status != old_status:
            try:
                from app.services.notification_helper import create_notification_for_member
                member_id = order.get("member_id")
                order_number = order.get("order_number") or f"ORD-{order_id[:8]}"
                
                # Determine notification message based on status
                title = ""
                body = ""
                
                if new_status == "preparing":
                    title = "🍳 Order Being Prepared!"
                    body = f"Your order #{order_number} is now being prepared. We'll notify you when it's ready!"
                elif new_status == "ready":
                    title = "✅ Your Order is Ready!"
                    body = f"Order #{order_number} is ready for pickup. Thank you for your patience!"
                elif new_status == "completed":
                    title = "🎉 Thank You for Visiting NutriCafe!"
                    body = f"We hope you enjoyed your meal! Order #{order_number} has been completed. See you again soon!"
                elif new_status == "cancelled":
                    title = "❌ Order Cancelled"
                    body = f"Your order #{order_number} has been cancelled."
                
                if title and body and member_id:
                    # Send notification to member (not to member dashboard as snackbar)
                    create_notification_for_member(
                        member_id=member_id,
                        title=title,
                        body=body,
                        notification_type="success" if new_status in ["ready", "completed"] else "info",
                        location_id=order.get("location_id"),
                        action_url="/member/cafe",
                        related_entity_type="cafe_order",
                        related_entity_id=order_id
                    )
            except Exception as notif_error:
                # Don't fail order update if notification fails
                logger.warning(f"Failed to create notification for order status update {order_id}: {str(notif_error)}")
        
        return {"ok": True}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating order {order_id}: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to update order: {str(e)}")


@router.delete("/orders/{order_id}")
async def delete_order(order_id: str, user=Depends(get_current_user)):
    """Delete cafe order"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Check if order exists and user has access
        order = get_doc("cafe_orders", order_id)
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")
        
        # Check location access (unless superadmin)
        location_filter = get_location_filter(user)
        if location_filter and order.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this order")
        
        # Delete the order
        delete_doc("cafe_orders", order_id)
        logger.info(f"Order {order_id} deleted by user {user.get('userId') or user.get('id')}")
        return {"ok": True, "message": "Order deleted successfully"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error deleting order {order_id}: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to delete order: {str(e)}")


# ============================================
# STAFF SHIFT TIMINGS
# ============================================

@router.get("/staff_shift_timings")
async def get_staff_shift_timings(user=Depends(get_current_user)):
    """Get cafe staff shift timings"""
    location_filter = get_location_filter(user)
    where = [("department", "==", "cafe")]
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    staff = list_docs("staff", limit=100, where=where)
    shift_timings = []
    
    for s in staff:
        shift_timings.append({
            "staff_id": s.get("id"),
            "name": s.get("name"),
            "shift_start": s.get("shift_start"),
            "shift_end": s.get("shift_end"),
            "working_days": s.get("working_days", [])
        })
    
    return shift_timings


@router.post("/staff_shift_timings")
async def update_staff_shift_timing(payload: dict, user=Depends(get_current_user)):
    """Update cafe staff shift timing"""
    staff_id = payload.get("staff_id")
    update_doc("staff", staff_id, {
        "shift_start": payload.get("shift_start"),
        "shift_end": payload.get("shift_end"),
        "working_days": payload.get("working_days")
    })
    return {"ok": True}


# ============================================
# STOCK TAKING
# ============================================

@router.get("/stock_taking")
async def get_stock_taking_records(user=Depends(get_current_user)):
    """Get stock taking records"""
    return list_docs("cafe_stock_taking", limit=500)


@router.post("/stock_taking")
async def create_stock_taking(payload: dict, user=Depends(get_current_user)):
    """Create stock taking record"""
    payload["taken_by"] = user.get("uid")
    payload["taken_at"] = datetime.utcnow().isoformat()
    record_id = create_doc("cafe_stock_taking", payload)
    return {"id": record_id}


# ============================================
# MEMBER NUTRITION PLANS
# ============================================

@router.get("/member-nutrition-plans")
async def get_member_nutrition_plans(user=Depends(get_current_user)):
    """Get all member nutrition plans for cafe staff to view and manage"""
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    # Get all nutrition plans
    where = []
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    plans = list_docs("nutrition_plans", limit=500, where=where if where else None)
    
    # Enrich with member data
    supabase = get_client()
    enriched_plans = []
    for plan in plans:
        member_id = plan.get("member_id")
        if member_id:
            try:
                member_result = supabase.table("members").select("id, first_name, last_name, phone, email").eq("id", member_id).execute()
                if member_result.data:
                    member = member_result.data[0]
                    plan["member_name"] = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                    plan["member_phone"] = member.get("phone", "")
                    plan["member_email"] = member.get("email", "")
            except:
                pass
        plan["plan_name"] = plan.get("name") or plan.get("plan_name") or "Nutrition Plan"
        enriched_plans.append(plan)
    
    return enriched_plans


@router.post("/member-nutrition-plans/assign")
async def assign_nutrition_plan(payload: dict, user=Depends(get_current_user)):
    """Assign or update nutrition plan for a member (cafe staff can assign plans)"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    member_id = payload.get("member_id")
    plan_id = payload.get("plan_id")
    
    if not member_id or not plan_id:
        raise HTTPException(status_code=400, detail="member_id and plan_id are required")
    
    # Get member's location
    supabase = get_client()
    member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
    if not member_result.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_id = member_result.data[0].get("location_id")
    user_location = get_location_filter(user)
    
    # Verify location access
    if user_location and location_id != user_location:
        raise HTTPException(status_code=403, detail="Access denied to this member's location")
    
    # Get the plan
    plan = get_doc("nutrition_plans", plan_id)
    if not plan:
        raise HTTPException(status_code=404, detail="Nutrition plan not found")
    
    # Update or create plan assignment
    plan_data = {
        "member_id": member_id,
        "assigned_by": user.get("uid") or user.get("userId") or user.get("id"),
        "assigned_at": datetime.utcnow().isoformat(),
        "assigned_via": "cafe"
    }
    
    # Update the plan with member assignment
    update_data = {
        "member_id": member_id,
        "status": "active",
        "updated_at": datetime.utcnow().isoformat()
    }
    update_doc("nutrition_plans", plan_id, update_data)
    
    return {"id": plan_id, "message": "Nutrition plan assigned successfully"}


# ============================================
# BIRTHDAY/ANNIVERSARY WISHES
# ============================================

@router.get("/birthday-anniversary-calls")
async def get_birthday_anniversary_calls(days_ahead: int = 7, user=Depends(get_current_user)):
    """Get members with upcoming birthdays/anniversaries for cafe staff to call"""
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    
    members = list_docs("members", limit=2000, where=where)
    today = datetime.utcnow().date()
    upcoming = []
    
    # Get existing wish calls to check if already called
    supabase = get_client()
    wish_calls_query = supabase.table("wish_calls").select("member_id, event_type, called_at").execute()
    called_members = {}
    if wish_calls_query.data:
        for call in wish_calls_query.data:
            member_id = call.get("member_id")
            event_type = call.get("event_type")
            if member_id and event_type:
                key = f"{member_id}_{event_type}"
                called_members[key] = True
    
    for member in members:
        member_id = member.get("id")
        if member.get("birthday"):
            try:
                bday = datetime.fromisoformat(str(member["birthday"]).replace("Z", "")).date()
                bday_this_year = bday.replace(year=today.year)
                days_until = (bday_this_year - today).days
                if 0 <= days_until <= days_ahead:
                    event_key = f"{member_id}_birthday" if member_id else None
                    upcoming.append({
                        **member,
                        "event_type": "birthday",
                        "days_until": days_until,
                        "event_date": str(bday_this_year),
                        "called": called_members.get(event_key, False) if event_key else False,
                        "call_recorded": called_members.get(event_key, False) if event_key else False
                    })
            except:
                pass
        
        if member.get("anniversary"):
            try:
                anniv = datetime.fromisoformat(str(member["anniversary"]).replace("Z", "")).date()
                anniv_this_year = anniv.replace(year=today.year)
                days_until = (anniv_this_year - today).days
                if 0 <= days_until <= days_ahead:
                    event_key = f"{member_id}_anniversary" if member_id else None
                    upcoming.append({
                        **member,
                        "event_type": "anniversary",
                        "days_until": days_until,
                        "event_date": str(anniv_this_year),
                        "called": called_members.get(event_key, False) if event_key else False,
                        "call_recorded": called_members.get(event_key, False) if event_key else False
                    })
            except:
                pass
    
    upcoming.sort(key=lambda x: x.get("days_until", 999))
    return upcoming


@router.post("/birthday-anniversary-calls")
async def record_birthday_anniversary_call(payload: dict, user=Depends(get_current_user)):
    """Record birthday/anniversary call made by cafe staff"""
    payload["called_by"] = user.get("uid") or user.get("userId") or user.get("id")
    payload["called_at"] = datetime.utcnow().isoformat()
    payload["department"] = "cafe"
    call_id = create_doc("wish_calls", payload)
    return {"id": call_id}


# ============================================
# FOLLOW-UPS
# ============================================

@router.get("/followups")
async def get_cafe_followups(user=Depends(get_current_user)):
    """Get follow-ups for cafe staff (diet plan follow-ups, meal compliance, etc.)"""
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    # Get follow-ups related to cafe/diet
    where = [("followup_type", "in", ["diet_plan", "meal_compliance", "cafe"])]
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    followups = list_docs("followups", limit=500, where=where)
    
    # Enrich with member data
    supabase = get_client()
    enriched_followups = []
    for followup in followups:
        member_id = followup.get("member_id")
        if member_id:
            try:
                member_result = supabase.table("members").select("id, first_name, last_name, phone").eq("id", member_id).execute()
                if member_result.data:
                    member = member_result.data[0]
                    followup["member_name"] = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                    followup["member_phone"] = member.get("phone", "")
            except:
                pass
        enriched_followups.append(followup)
    
    return enriched_followups


@router.post("/followups")
async def create_cafe_followup(payload: dict, user=Depends(get_current_user)):
    """Create a follow-up record for cafe staff"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    member_id = payload.get("member_id")
    if not member_id:
        raise HTTPException(status_code=400, detail="member_id is required")
    
    # Get member's location
    supabase = get_client()
    member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
    if not member_result.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_id = member_result.data[0].get("location_id")
    user_location = get_location_filter(user)
    
    # Verify location access
    if user_location and location_id != user_location:
        raise HTTPException(status_code=403, detail="Access denied to this member's location")
    
    followup_data = {
        "member_id": member_id,
        "staff_id": user.get("uid") or user.get("userId") or user.get("id"),
        "followup_type": payload.get("followup_type", "cafe"),
        "notes": payload.get("notes", ""),
        "status": payload.get("status", "pending"),
        "next_followup_date": payload.get("next_followup_date"),
        "location_id": location_id,
        "created_by": user.get("uid") or user.get("userId") or user.get("id"),
        "created_at": datetime.utcnow().isoformat()
    }
    
    followup_id = create_doc("followups", followup_data)
    return {"id": followup_id}


# =====================================================
# CAFE PACKAGES
# =====================================================

@router.get("/packages")
async def get_cafe_packages(
    location_id: str = None,
    active_only: bool = True,
    user=Depends(get_current_user)
):
    """Get cafe packages with optional filters"""
    from app.deps import get_location_filter
    
    location_filter = get_location_filter(user)
    final_location = location_id or location_filter
    
    where = []
    if active_only:
        where.append(("is_active", "==", True))
    if final_location:
        where.append(("location_id", "==", final_location))
    
    packages = list_docs("cafe_packages", limit=500, where=where or None)
    return packages


@router.get("/packages/{package_id}")
async def get_cafe_package(package_id: str, user=Depends(get_current_user)):
    """Get a single cafe package by ID"""
    package = get_doc("cafe_packages", package_id)
    if not package:
        raise HTTPException(status_code=404, detail="Package not found")
    return package


@router.post("/packages")
async def create_cafe_package(payload: dict, user=Depends(get_current_user)):
    """Create a new cafe package"""
    from app.deps import get_location_filter
    
    location_filter = get_location_filter(user)
    
    package_data = {
        "name": payload.get("name"),
        "description": payload.get("description", ""),
        "items": payload.get("items", []),
        "original_price": payload.get("original_price"),
        "package_price": payload.get("package_price"),
        "discount_percentage": payload.get("discount_percentage"),
        "valid_from": payload.get("valid_from"),
        "valid_to": payload.get("valid_to"),
        "max_orders_per_day": payload.get("max_orders_per_day"),
        "location_id": payload.get("location_id") or location_filter,
        "is_active": payload.get("is_active", True),
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    package_id = create_doc("cafe_packages", package_data)
    return {"id": package_id, "message": "Cafe package created successfully"}


@router.patch("/packages/{package_id}")
async def update_cafe_package(package_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a cafe package"""
    existing = get_doc("cafe_packages", package_id)
    if not existing:
        raise HTTPException(status_code=404, detail="Package not found")
    
    payload["updated_at"] = datetime.utcnow().isoformat()
    update_doc("cafe_packages", package_id, payload)
    return {"ok": True, "message": "Package updated successfully"}


@router.delete("/packages/{package_id}")
async def delete_cafe_package(package_id: str, user=Depends(get_current_user)):
    """Delete a cafe package (soft delete by setting is_active=false)"""
    existing = get_doc("cafe_packages", package_id)
    if not existing:
        raise HTTPException(status_code=404, detail="Package not found")
    
    update_doc("cafe_packages", package_id, {
        "is_active": False,
        "updated_at": datetime.utcnow().isoformat()
    })
    return {"ok": True, "message": "Package deleted successfully"}
