from __future__ import annotations

from typing import Any, Dict, Optional
from google.cloud import firestore
import os


_client = None


def get_client() -> firestore.Client:
    """Get or create Firestore client.
    
    Works with:
    - Cloud Run: Uses Application Default Credentials automatically
    - Local dev with service account key: Set GOOGLE_APPLICATION_CREDENTIALS
    - Local dev with emulator: Set FIRESTORE_EMULATOR_HOST
    """
    global _client
    if _client is None:
        try:
            # Cloud Run and environments with Application Default Credentials
            # will automatically use the service account attached to the service
            _client = firestore.Client()
        except Exception as e:
            # If Application Default Credentials not available, try explicit credentials
            cred_path = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
            if cred_path and os.path.exists(cred_path):
                try:
                    import firebase_admin
                    from firebase_admin import credentials
                    if not firebase_admin._apps:
                        cred = credentials.Certificate(cred_path)
                        firebase_admin.initialize_app(cred)
                    _client = firestore.Client()
                except Exception:
                    # Return None to prevent import errors, will fail on actual operations
                    pass
            else:
                # For development without credentials, return None
                # It will fail on actual operations but won't break imports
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

