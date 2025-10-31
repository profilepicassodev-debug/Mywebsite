from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import MemberCreate, Member
from app.services.firestore import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user


router = APIRouter(prefix="/members", tags=["members"])


@router.post("", response_model=dict)
async def create_member(payload: MemberCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "active"})
    new_id = create_doc("members", data)
    return {"id": new_id}


@router.get("/{member_id}", response_model=Member | dict)
async def get_member(member_id: str, user=Depends(get_current_user)):
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    return doc


@router.get("", response_model=list[Member] | list[dict])
async def list_members(user=Depends(get_current_user)):
    return list_docs("members", limit=500)


@router.patch("/{member_id}")
async def update_member(member_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("members", member_id, payload)
    return {"ok": True}


@router.delete("/{member_id}")
async def delete_member(member_id: str, user=Depends(get_current_user)):
    delete_doc("members", member_id)
    return {"ok": True}


