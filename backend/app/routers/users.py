from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query
from app.deps import require_roles
from app.services.firestore import list_docs, create_doc


router = APIRouter(prefix="/users", tags=["users"])


@router.post("/{uid}/role")
async def set_role(uid: str, role: str, _: dict = Depends(require_roles("admin"))):
    try:
        # Update user role in Firestore
        from app.services.firestore import update_doc
        update_doc("users", uid, {"role": role, "updated_at": datetime.utcnow().isoformat()})
        return {"ok": True}
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.get("/audit_trail")
async def get_audit_trail(
    action_type: str = Query(None, description="Filter by action type"),
    limit: int = Query(100, ge=1, le=1000),
    user: dict = Depends(require_roles("admin"))
):
    """Get audit trail logs"""
    where = [("action_type", "==", action_type)] if action_type else None
    logs = list_docs("audit_logs", limit=limit, where=where)
    return logs


def log_audit_action(user_id: str, action_type: str, description: str, resource_id: str = None, ip_address: str = None):
    """Helper function to log audit actions"""
    log_data = {
        "user_id": user_id,
        "user_name": None,  # Can be populated from user profile
        "action_type": action_type,
        "description": description,
        "resource_id": resource_id,
        "ip_address": ip_address,
        "timestamp": datetime.utcnow().isoformat()
    }
    create_doc("audit_logs", log_data)


