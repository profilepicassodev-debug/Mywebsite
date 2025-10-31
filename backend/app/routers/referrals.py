from fastapi import APIRouter, Depends
from app.models.schemas import ReferralCreate
from app.services.firestore import create_doc, list_docs
from app.deps import get_current_user, require_roles
from app.services.firestore import update_doc


router = APIRouter(prefix="/referrals", tags=["referrals"])


@router.post("")
async def create_referral(payload: ReferralCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "pending", "created_by": user.get("uid")})
    rid = create_doc("referrals", data)
    return {"id": rid}


@router.get("")
async def list_referrals(status: str | None = None, user=Depends(get_current_user)):
    where = [("status", "==", status)] if status else None
    return list_docs("referrals", limit=500, where=where)


@router.patch("/{referral_id}/reward")
async def reward_referral(referral_id: str, reward_type: str = "membership_extension", user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("referrals", referral_id, {"status": "successful", "reward_type": reward_type, "rewarded_by": user.get("uid")})
    return {"ok": True}


