"""
Database service using Supabase (PostgreSQL).
Maintains the same interface as the old Firestore implementation for compatibility.
"""
from __future__ import annotations

from typing import Any, Dict, Optional, List
import uuid
from app.services.supabase_client import get_client


def get_db():
    """Get Supabase client."""
    return get_client()


# Proxy class for backward compatibility with db.collection() pattern
class _DBProxy:
    def collection(self, collection_name: str):
        """Returns a table query builder."""
        return get_client().table(collection_name)
    
    def table(self, table_name: str):
        """Direct table access."""
        return get_client().table(table_name)
    
    def __getattr__(self, name):
        return getattr(get_client(), name)


db = _DBProxy()


def create_doc(collection: str, data: Dict[str, Any], doc_id: Optional[str] = None) -> str:
    """
    Create a document in a table.
    
    Args:
        collection: Table name
        data: Data to insert
        doc_id: Optional ID (will be generated if not provided)
        
    Returns:
        The document ID
    """
    client = get_client()
    
    if doc_id:
        data["id"] = doc_id
    elif "id" not in data:
        data["id"] = str(uuid.uuid4())
    
    result = client.table(collection).insert(data).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0].get("id", data["id"])
    return data["id"]


def get_doc(collection: str, doc_id: str) -> Optional[Dict[str, Any]]:
    """
    Get a document by ID.
    
    Args:
        collection: Table name
        doc_id: Document ID
        
    Returns:
        Document data or None if not found
    """
    client = get_client()
    result = client.table(collection).select("*").eq("id", doc_id).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0]
    return None


def list_docs(
    collection: str, 
    limit: int = 100, 
    where: List[tuple[str, str, Any]] | None = None,
    order_by: str | None = None,
    order_desc: bool = False
) -> List[Dict[str, Any]]:
    """
    List documents from a table.
    
    Args:
        collection: Table name
        limit: Maximum number of documents to return
        where: List of filter tuples (field, operator, value)
               Operators: "==", "!=", ">", "<", ">=", "<=", "in", "like", "ilike"
        order_by: Field to order by
        order_desc: Whether to order descending
        
    Returns:
        List of documents
    """
    client = get_client()
    query = client.table(collection).select("*")
    
    if where:
        for field, op, value in where:
            if op == "==":
                query = query.eq(field, value)
            elif op == "!=":
                query = query.neq(field, value)
            elif op == ">":
                query = query.gt(field, value)
            elif op == "<":
                query = query.lt(field, value)
            elif op == ">=":
                query = query.gte(field, value)
            elif op == "<=":
                query = query.lte(field, value)
            elif op == "in":
                query = query.in_(field, value)
            elif op == "like":
                query = query.like(field, value)
            elif op == "ilike":
                query = query.ilike(field, value)
            elif op == "array-contains":
                # For array contains, use the contains operator
                query = query.contains(field, [value])
    
    if order_by:
        query = query.order(order_by, desc=order_desc)
    
    query = query.limit(limit)
    
    try:
        result = query.execute()
        return result.data if result.data else []
    except Exception as e:
        # Log the error for debugging
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Supabase query error in list_docs: {str(e)}", exc_info=True)
        # Re-raise to let caller handle it
        raise


def update_doc(collection: str, doc_id: str, data: Dict[str, Any]) -> None:
    """
    Update a document.
    
    Args:
        collection: Table name
        doc_id: Document ID
        data: Data to update (will be merged with existing data)
    """
    client = get_client()
    # Remove id from data if present to avoid conflicts
    update_data = {k: v for k, v in data.items() if k != "id"}
    client.table(collection).update(update_data).eq("id", doc_id).execute()


def delete_doc(collection: str, doc_id: str) -> None:
    """
    Delete a document.
    
    Args:
        collection: Table name
        doc_id: Document ID
    """
    client = get_client()
    client.table(collection).delete().eq("id", doc_id).execute()


def query_docs(
    collection: str,
    filters: Dict[str, Any] | None = None,
    limit: int = 100,
    offset: int = 0,
    order_by: str | None = None,
    order_desc: bool = False
) -> List[Dict[str, Any]]:
    """
    Advanced query with dictionary-based filters.
    
    Args:
        collection: Table name
        filters: Dictionary of field -> value for equality filters
        limit: Maximum results
        offset: Skip first N results
        order_by: Field to order by
        order_desc: Order descending
        
    Returns:
        List of matching documents
    """
    client = get_client()
    query = client.table(collection).select("*")
    
    if filters:
        for field, value in filters.items():
            query = query.eq(field, value)
    
    if order_by:
        query = query.order(order_by, desc=order_desc)
    
    query = query.range(offset, offset + limit - 1)
    result = query.execute()
    
    return result.data if result.data else []


def count_docs(collection: str, filters: Dict[str, Any] | None = None) -> int:
    """
    Count documents in a table.
    
    Args:
        collection: Table name
        filters: Optional filters
        
    Returns:
        Count of matching documents
    """
    client = get_client()
    query = client.table(collection).select("*", count="exact")
    
    if filters:
        for field, value in filters.items():
            query = query.eq(field, value)
    
    result = query.execute()
    return result.count if result.count else 0


def upsert_doc(collection: str, data: Dict[str, Any], doc_id: Optional[str] = None) -> str:
    """
    Insert or update a document.
    
    Args:
        collection: Table name
        data: Data to upsert
        doc_id: Optional document ID
        
    Returns:
        Document ID
    """
    client = get_client()
    
    if doc_id:
        data["id"] = doc_id
    elif "id" not in data:
        data["id"] = str(uuid.uuid4())
    
    result = client.table(collection).upsert(data).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0].get("id", data["id"])
    return data["id"]
