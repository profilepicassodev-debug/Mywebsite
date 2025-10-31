from __future__ import annotations

from typing import Any, Dict, Optional
from google.cloud import firestore


def get_client() -> firestore.Client:
    return firestore.Client()


def create_doc(collection: str, data: Dict[str, Any], doc_id: Optional[str] = None) -> str:
    db = get_client()
    if doc_id:
        db.collection(collection).document(doc_id).set(data)
        return doc_id
    ref = db.collection(collection).add(data)[1]
    return ref.id


def get_doc(collection: str, doc_id: str) -> Optional[Dict[str, Any]]:
    db = get_client()
    snap = db.collection(collection).document(doc_id).get()
    if not snap.exists:
        return None
    d = snap.to_dict() or {}
    d["id"] = snap.id
    return d


def list_docs(collection: str, limit: int = 100, where: list[tuple[str, str, Any]] | None = None):
    db = get_client()
    q = db.collection(collection)
    if where:
        for field, op, value in where:
            q = q.where(field, op, value)
    snaps = q.limit(limit).stream()
    return [{"id": s.id, **(s.to_dict() or {})} for s in snaps]


def update_doc(collection: str, doc_id: str, data: Dict[str, Any]):
    db = get_client()
    db.collection(collection).document(doc_id).set(data, merge=True)


def delete_doc(collection: str, doc_id: str):
    db = get_client()
    db.collection(collection).document(doc_id).delete()

