from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/transportation", tags=["transportation"])

@router.get("/routes")
async def get_routes(user=Depends(get_current_user)):
    return list_docs("transportation_routes", limit=500)

@router.post("/routes")
async def create_route(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    route_id = create_doc("transportation_routes", payload)
    return {"id": route_id}

@router.get("/member_route/{member_id}")
async def get_member_route(member_id: str, user=Depends(get_current_user)):
    routes = list_docs("transportation_routes", limit=100, where=[("member_id", "==", member_id)])
    return routes[0] if routes else None

@router.patch("/routes/{route_id}")
async def update_route(route_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("transportation_routes", route_id, payload)
    return {"ok": True}

@router.delete("/routes/{route_id}")
async def delete_route(route_id: str, user=Depends(get_current_user)):
    delete_doc("transportation_routes", route_id)
    return {"ok": True}

@router.post("/routes/{route_id}/assign-member")
async def assign_member_to_route(route_id: str, payload: dict, user=Depends(get_current_user)):
    """Assign a member to a transportation route"""
    member_id = payload.get("member_id")
    if not member_id:
        from fastapi import HTTPException
        raise HTTPException(status_code=400, detail="member_id is required")
    
    # Update the route to include member_id
    # Note: The schema allows one member_id per route, but we can also store in a junction table
    # For now, we'll update the route's member_id
    update_doc("transportation_routes", route_id, {"member_id": member_id})
    return {"ok": True}
