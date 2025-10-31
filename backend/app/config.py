from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    project_id: str | None = None
    firestore_emulator_host: str | None = None
    google_application_credentials: str | None = None
    allow_origins: str = "*"
    environment: str = "local"

    class Config:
        env_file = ".env"


settings = Settings()

