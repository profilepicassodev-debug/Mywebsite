from __future__ import annotations

from typing import Any, Dict, Optional
from google.cloud import firestore
import os


_client = None


def get_client() -> firestore.Client:
    """Get or create Firestore client."""
    global _client
    if _client is None:
        # Only initialize if credentials are available
        if os.getenv("GOOGLE_APPLICATION_CREDENTIALS") or os.getenv("FIRESTORE_EMULATOR_HOST"):
            _client = firestore.Client()
        else:
            # For development without credentials, create client anyway
            # It will fail on actual operations but won't break imports
            try:
                _client = firestore.Client()
            except Exception:
                # Return None to prevent import errors
                pass
    return _client


# Export db for backward compatibility
# Note: This is a lazy proxy that will initialize the client when needed
class _DBProxy:
    def collection(self, collection_name: str):
        client = get_client()
        if client is None:
            raise RuntimeError("Firestore client not initialized. Set GOOGLE_APPLICATION_CREDENTIALS environment variable.")
        return client.collection(collection_name)
    
    def __getattr__(self, name):
        client = get_client()
        if client is None:
            raise RuntimeError("Firestore client not initialized. Set GOOGLE_APPLICATION_CREDENTIALS environment variable.")
        return getattr(client, name)


db = _DBProxy()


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

