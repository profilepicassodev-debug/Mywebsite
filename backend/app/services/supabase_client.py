"""
Supabase client singleton for database operations.
"""
from supabase import create_client, Client
from app.config import settings

_client: Client | None = None


def get_client() -> Client:
    """Get or create Supabase client."""
    global _client
    if _client is None:
        url = settings.supabase_url or os.getenv("SUPABASE_URL", "")
        key = settings.supabase_anon_key or os.getenv("SUPABASE_ANON_KEY", "")
        if not url or not key:
            raise RuntimeError(
                "Supabase not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY environment variables."
            )
        _client = create_client(url, key)
    return _client


def get_admin_client() -> Client:
    """Get Supabase client with service role key for admin operations."""
    url = settings.supabase_url or os.getenv("SUPABASE_URL", "")
    key = settings.supabase_service_role_key or os.getenv("SUPABASE_SERVICE_ROLE_KEY", "")
    if not url or not key:
        raise RuntimeError(
            "Supabase admin not configured. Set SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY environment variables."
        )
    return create_client(url, key)


# Convenience alias
supabase = get_client
