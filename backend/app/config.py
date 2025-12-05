from pydantic_settings import BaseSettings
import os


class Settings(BaseSettings):
    # Supabase Configuration
    supabase_url: str = os.getenv("SUPABASE_URL", "https://aeliqzsalbuvamkrncyp.supabase.co")
    supabase_anon_key: str = os.getenv("SUPABASE_ANON_KEY", "")
    supabase_service_role_key: str = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "")
    
    # Database direct connection (optional, for raw SQL)
    database_url: str = os.getenv("DATABASE_URL", "")
    
    # CORS - default to allow all if not set
    allow_origins: str = os.getenv("ALLOW_ORIGINS", "*")
    
    # JWT Secrets
    jwt_secret: str = os.getenv("JWT_SECRET", "")
    jwt_refresh_secret: str = os.getenv("JWT_REFRESH_SECRET", "")
    
    # Environment
    environment: str = os.getenv("ENVIRONMENT", "production")
    
    # Storage
    supabase_storage_bucket: str = os.getenv("SUPABASE_STORAGE_BUCKET", "")

    class Config:
        env_file = ".env"
        case_sensitive = False


try:
    settings = Settings()
except Exception as e:
    # Fallback to environment variables directly if Settings fails
    import warnings
    warnings.warn(f"Failed to load Settings: {e}. Using environment variables directly.")
    settings = type('Settings', (), {
        'supabase_url': os.getenv("SUPABASE_URL", "https://aeliqzsalbuvamkrncyp.supabase.co"),
        'supabase_anon_key': os.getenv("SUPABASE_ANON_KEY", ""),
        'supabase_service_role_key': os.getenv("SUPABASE_SERVICE_ROLE_KEY", ""),
        'database_url': os.getenv("DATABASE_URL", ""),
        'allow_origins': os.getenv("ALLOW_ORIGINS", "*"),
        'jwt_secret': os.getenv("JWT_SECRET", ""),
        'jwt_refresh_secret': os.getenv("JWT_REFRESH_SECRET", ""),
        'environment': os.getenv("ENVIRONMENT", "production"),
        'supabase_storage_bucket': os.getenv("SUPABASE_STORAGE_BUCKET", ""),
    })()

