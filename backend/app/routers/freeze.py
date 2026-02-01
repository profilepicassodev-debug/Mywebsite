from fastapi import APIRouter, Depends, HTTPException, Query
from datetime import datetime
from app.models.schemas import FreezeCreate
from app.services.supabase import create_doc, list_docs, get_doc, update_doc, delete_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user, require_roles, get_location_filter


router = APIRouter(prefix="/freezes", tags=["freeze"])


@router.post("")
async def create_freeze(payload: FreezeCreate, user=Depends(get_current_user)):
    try:
        # Convert date objects to ISO format strings for JSON serialization
        data = payload.model_dump(mode='json')
        
        # Remove None values for optional fields to avoid inserting NULL into non-existent columns
        # This is a temporary workaround until the database schema is updated
        data = {k: v for k, v in data.items() if v is not None}
        
        # Set location_id from user context if not provided
        # Get member's location_id from member document
        member_doc = get_doc("members", payload.member_id) if hasattr(payload, 'member_id') else None
        if member_doc and member_doc.get("location_id"):
            data["location_id"] = member_doc.get("location_id")
        elif not data.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
            elif user.get("role") != "superadmin":
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Get user ID (userId or id)
        user_id = user.get("userId") or user.get("id")
        data.update({
            "status": "pending",
            "created_by": user_id,
            "updated_at": datetime.now().isoformat()
        })
        fid = create_doc("freezes", data)
        
        # Create notifications for location admins about new freeze request
        try:
            from app.services.notification_helper import create_notifications_for_location_admins
            member = get_doc("members", payload.member_id) if hasattr(payload, 'member_id') else None
            if member:
                member_name = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip() or member.get('name', 'Member')
                freeze_location_id = data.get("location_id") or member.get("location_id")
                
                if freeze_location_id:
                    create_notifications_for_location_admins(
                        title="New Freeze Request",
                        body=f"{member_name} has requested a membership freeze",
                        location_id=freeze_location_id,
                        notification_type="info",
                        member_id=payload.member_id,
                        action_url="/admin/freezes",
                        related_entity_type="freeze",
                        related_entity_id=fid
                    )
                else:
                    # Fallback: create a general notification
                    from app.services.notification_helper import create_notification
                    create_notification(
                        title="New Freeze Request",
                        body=f"{member_name} has requested a membership freeze",
                        notification_type="info",
                        member_id=payload.member_id,
                        action_url="/admin/freezes",
                        related_entity_type="freeze",
                        related_entity_id=fid
                    )
        except Exception as notif_error:
            import logging
            logger = logging.getLogger(__name__)
            logger.warning(f"Failed to create notification for freeze {fid}: {str(notif_error)}")
        
        return {"id": fid}
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error creating freeze: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to create freeze: {str(e)}")


@router.get("")
async def list_freezes(
    status: str | None = Query(None),
    from_date: str | None = Query(None),
    to_date: str | None = Query(None),
    user=Depends(get_current_user)
):
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Build query using Supabase client directly for better control
        query = supabase.table("freezes").select("*").order("created_at", desc=True).limit(500)
        
        # Apply filters
        if status and status != "all":
            query = query.eq("status", status)
        
        if from_date:
            query = query.gte("start_date", from_date)
        
        if to_date:
            query = query.lte("end_date", to_date)
        
        # Apply location filter (unless superadmin)
        if location_filter is not None:
            query = query.eq("location_id", location_filter)
        
        result = query.execute()
        freezes = result.data if result.data else []
        
        # Join with members data
        for freeze in freezes:
            if freeze.get("member_id"):
                try:
                    member = get_doc("members", freeze["member_id"])
                    if member:
                        freeze["member"] = member
                except Exception as e:
                    import logging
                    logger = logging.getLogger(__name__)
                    logger.warning(f"Error fetching member {freeze.get('member_id')}: {str(e)}")
                    pass
        
        return freezes
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error listing freezes: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to list freezes: {str(e)}")


@router.get("/{freeze_id}")
async def get_freeze(freeze_id: str, user=Depends(get_current_user)):
    try:
        freeze = get_doc("freezes", freeze_id)
        if not freeze:
            raise HTTPException(status_code=404, detail="Freeze not found")
        if freeze.get("member_id"):
            try:
                member = get_doc("members", freeze["member_id"])
                if member:
                    freeze["member"] = member
            except Exception as e:
                import logging
                logger = logging.getLogger(__name__)
                logger.warning(f"Error fetching member {freeze.get('member_id')}: {str(e)}")
        return freeze
    except HTTPException:
        raise
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error getting freeze: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to get freeze: {str(e)}")


@router.put("/{freeze_id}")
async def update_freeze(freeze_id: str, payload: dict, user=Depends(get_current_user)):
    data = payload.copy()
    data["updated_at"] = datetime.now().isoformat()
    update_doc("freezes", freeze_id, data)
    return {"ok": True}


@router.delete("/{freeze_id}")
async def delete_freeze(freeze_id: str, user=Depends(require_roles("admin", "superadmin", "front_desk"))):
    delete_doc("freezes", freeze_id)
    return {"ok": True}


@router.patch("/{freeze_id}/approve")
async def approve_freeze(freeze_id: str, user=Depends(require_roles("admin", "front_desk", "superadmin"))):
    try:
        user_id = user.get("userId") or user.get("id")
        freeze = get_doc("freezes", freeze_id)
        if not freeze:
            raise HTTPException(status_code=404, detail="Freeze not found")
        
        update_doc("freezes", freeze_id, {
            "status": "approved",
            "approved_by": user_id,
            "updated_at": datetime.now().isoformat()
        })
        
        # Notify member about freeze approval
        try:
            from app.services.notification_helper import create_notification
            member = get_doc("members", freeze.get("member_id")) if freeze.get("member_id") else None
            if member:
                member_name = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip() or member.get('name', 'Member')
                start_date = freeze.get("start_date", "")
                end_date = freeze.get("end_date", "")
                
                create_notification(
                    title="✅ Freeze Request Approved",
                    body=f"Your membership freeze from {start_date} to {end_date} has been approved.",
                    notification_type="success",
                    member_id=freeze.get("member_id"),
                    user_id=freeze.get("member_id"),  # For member notifications
                    action_url="/member/freezes",
                    related_entity_type="freeze",
                    related_entity_id=freeze_id
                )
        except Exception as notif_error:
            import logging
            logger = logging.getLogger(__name__)
            logger.warning(f"Failed to create approval notification for freeze {freeze_id}: {str(notif_error)}")
        
        return {"ok": True}
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error approving freeze: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to approve freeze: {str(e)}")


@router.patch("/{freeze_id}/reject")
async def reject_freeze(freeze_id: str, reason: str | None = None, user=Depends(require_roles("admin", "front_desk", "superadmin"))):
    try:
        user_id = user.get("userId") or user.get("id")
        freeze = get_doc("freezes", freeze_id)
        if not freeze:
            raise HTTPException(status_code=404, detail="Freeze not found")
        
        update_data = {
            "status": "rejected",
            "approved_by": user_id,
            "updated_at": datetime.now().isoformat()
        }
        if reason:
            update_data["reason"] = reason
        update_doc("freezes", freeze_id, update_data)
        
        # Notify member about freeze rejection
        try:
            from app.services.notification_helper import create_notification
            member = get_doc("members", freeze.get("member_id")) if freeze.get("member_id") else None
            if member:
                rejection_reason = reason or "No reason provided"
                
                create_notification(
                    title="❌ Freeze Request Rejected",
                    body=f"Your membership freeze request has been rejected. Reason: {rejection_reason}",
                    notification_type="error",
                    member_id=freeze.get("member_id"),
                    user_id=freeze.get("member_id"),  # For member notifications
                    action_url="/member/freezes",
                    related_entity_type="freeze",
                    related_entity_id=freeze_id
                )
        except Exception as notif_error:
            import logging
            logger = logging.getLogger(__name__)
            logger.warning(f"Failed to create rejection notification for freeze {freeze_id}: {str(notif_error)}")
        
        return {"ok": True}
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error rejecting freeze: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to reject freeze: {str(e)}")


