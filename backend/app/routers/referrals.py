from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import ReferralCreate
from app.services.firestore import create_doc, list_docs
from app.deps import get_current_user, require_roles, get_location_filter
from app.services.firestore import update_doc


router = APIRouter(prefix="/referrals", tags=["referrals"])


@router.post("")
async def create_referral(payload: ReferralCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"status": "pending", "created_by": user.get("uid")})
    rid = create_doc("referrals", data)
    return {"id": rid}


@router.get("")
async def list_referrals(status: str | None = None, user=Depends(get_current_user)):
    where = []
    if status:
        where.append(("status", "==", status))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("referrals", limit=500, where=where or None)


@router.patch("/{referral_id}/reward")
async def reward_referral(referral_id: str, reward_type: str = "membership_extension", user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("referrals", referral_id, {"status": "successful", "reward_type": reward_type, "rewarded_by": user.get("uid")})
    return {"ok": True}


