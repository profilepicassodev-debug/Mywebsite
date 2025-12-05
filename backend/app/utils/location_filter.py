"""
Location-based data filtering utility.

This module provides utilities for filtering data based on the user's location context.
Superadmins can access all locations, while regular users are restricted to their assigned location.
"""

from typing import List, Tuple, Optional, Any


def get_location_filter(user: dict) -> List[Tuple[str, str, Any]]:
    """
    Get location filter based on user's role and location.
    
    - Superadmins: No filter (can see all locations)
    - Other users: Filtered to their assigned location_id
    
    Args:
        user: User dict containing 'role' and 'location_id'
        
    Returns:
        List of filter tuples compatible with Supabase queries.
        Empty list for superadmins, location filter for others.
    """
    role = user.get("role", "").lower()
    
    # Superadmin has access to ALL locations
    if role in ("superadmin", "super_admin"):
        return []
    
    # Get user's location
    location_id = user.get("location_id")
    
    # If user has a location, filter by it
    if location_id:
        return [("location_id", "eq", location_id)]
    
    # No location filter if location is not set
    return []


def get_location_id(user: dict) -> Optional[str]:
    """
    Get the user's location_id.
    
    Args:
        user: User dict containing location information
        
    Returns:
        location_id string or None if not set
    """
    return user.get("location_id")


def is_superadmin(user: dict) -> bool:
    """
    Check if user is a superadmin.
    
    Args:
        user: User dict containing role information
        
    Returns:
        True if user is superadmin, False otherwise
    """
    role = user.get("role", "").lower()
    return role in ("superadmin", "super_admin")


def can_access_location(user: dict, target_location_id: str) -> bool:
    """
    Check if user can access data for a specific location.
    
    Args:
        user: User dict containing role and location information
        target_location_id: The location ID to check access for
        
    Returns:
        True if user can access the location, False otherwise
    """
    # Superadmins can access all locations
    if is_superadmin(user):
        return True
    
    # Check if user's location matches target
    user_location = user.get("location_id")
    return user_location == target_location_id


def apply_location_filter_to_query(filters: List[Tuple], user: dict) -> List[Tuple]:
    """
    Apply location filter to an existing list of filters.
    
    Args:
        filters: Existing list of filter tuples
        user: User dict for location context
        
    Returns:
        Updated filter list with location filter applied if needed
    """
    location_filter = get_location_filter(user)
    if location_filter:
        return filters + location_filter
    return filters
