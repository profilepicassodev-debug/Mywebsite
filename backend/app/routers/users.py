from fastapi import APIRouter, Depends, HTTPException
from firebase_admin import auth
from app.deps import require_roles


router = APIRouter(prefix="/users", tags=["users"])


@router.post("/{uid}/role")
async def set_role(uid: str, role: str, _: dict = Depends(require_roles("admin"))):
    try:
        auth.set_custom_user_claims(uid, {"role": role})
        return {"ok": True}
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=400, detail=str(exc)) from exc


