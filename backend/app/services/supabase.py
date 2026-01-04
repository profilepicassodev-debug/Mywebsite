"""
Database service using Supabase (PostgreSQL).
Maintains the same interface as the old Firestore implementation for compatibility.
"""
from __future__ import annotations

from typing import Any, Dict, Optional, List
import uuid
from app.services.supabase_client import get_admin_client  # Use admin client to bypass RLS


def get_db():
    """Get Supabase client (admin client to bypass RLS)."""
    return get_admin_client()


# Proxy class for backward compatibility with db.collection() pattern
class _DBProxy:
    def collection(self, collection_name: str):
        """Returns a table query builder."""
        return get_admin_client().table(collection_name)
    
    def table(self, table_name: str):
        """Direct table access."""
        return get_admin_client().table(table_name)
    
    def __getattr__(self, name):
        return getattr(get_admin_client(), name)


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
    import json
    from datetime import date, datetime
    
    client = get_admin_client()
    
    if doc_id:
        data["id"] = doc_id
    elif "id" not in data:
        data["id"] = str(uuid.uuid4())
    
    # Ensure all date/datetime objects are serialized to strings
    def serialize_value(v):
        if isinstance(v, (date, datetime)):
            return v.isoformat()
        elif isinstance(v, dict):
            return {k: serialize_value(val) for k, val in v.items()}
        elif isinstance(v, list):
            return [serialize_value(item) for item in v]
        return v
    
    # Serialize any remaining date objects
    data = {k: serialize_value(v) for k, v in data.items()}
    
    # Filter out None values to avoid schema cache issues
    # Only include fields that have actual values
    filtered_data = {k: v for k, v in data.items() if v is not None}
    
    try:
        result = client.table(collection).insert(filtered_data).execute()
        
        if result.data and len(result.data) > 0:
            return result.data[0].get("id", data["id"])
        return data["id"]
    except Exception as e:
        # Re-raise with more context
        import logging
        logger = logging.getLogger(__name__)
        error_msg = str(e)
        logger.error(f"Error creating document in {collection}: {error_msg}", exc_info=True)
        logger.error(f"Data being inserted: {filtered_data}", exc_info=False)
        # Check if it's a unique constraint violation or other database error
        if "unique" in error_msg.lower() or "duplicate" in error_msg.lower() or "23505" in error_msg:
            raise ValueError(f"Duplicate entry: {error_msg}")
        # Check if it's a column doesn't exist error
        if "column" in error_msg.lower() and ("does not exist" in error_msg.lower() or "not found" in error_msg.lower()):
            raise ValueError(f"Database schema error: {error_msg}. Please run the schema migration to add missing columns.")
        raise


def get_doc(collection: str, doc_id: str) -> Optional[Dict[str, Any]]:
    """
    Get a document by ID.
    
    Args:
        collection: Table name
        doc_id: Document ID
        
    Returns:
        Document data or None if not found
    """
    client = get_admin_client()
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
    client = get_admin_client()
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
    client = get_admin_client()
    # Remove id from data if present to avoid conflicts
    # Also filter out None values to avoid schema cache issues
    update_data = {k: v for k, v in data.items() if k != "id" and v is not None}
    client.table(collection).update(update_data).eq("id", doc_id).execute()


def delete_doc(collection: str, doc_id: str) -> None:
    """
    Delete a document.
    
    Args:
        collection: Table name
        doc_id: Document ID
    """
    client = get_admin_client()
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
    client = get_admin_client()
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
    client = get_admin_client()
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
    client = get_admin_client()
    
    if doc_id:
        data["id"] = doc_id
    elif "id" not in data:
        data["id"] = str(uuid.uuid4())
    
    # Filter out None values to avoid schema cache issues
    filtered_data = {k: v for k, v in data.items() if v is not None}
    
    result = client.table(collection).upsert(filtered_data).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0].get("id", data["id"])
    return data["id"]
