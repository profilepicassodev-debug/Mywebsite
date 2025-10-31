from fastapi import Depends, HTTPException, Header
from firebase_admin import auth
from typing import Optional


async def get_current_user(authorization: Optional[str] = Header(None)):
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="Missing bearer token")
    token = authorization.split(" ", 1)[1]
    try:
        decoded = auth.verify_id_token(token)
        return decoded  # contains uid, email, custom claims
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=401, detail="Invalid token") from exc


def require_roles(*allowed_roles: str):
    async def checker(user=Depends(get_current_user)):
        role = user.get("role") or user.get("claims", {}).get("role")
        if allowed_roles and role not in allowed_roles:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        return user

    return checker

