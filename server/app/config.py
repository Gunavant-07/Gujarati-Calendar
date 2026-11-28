import os
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    APP_NAME: str = "Gujarati Panchang API"
    APP_VERSION: str = "1.0.0"
    API_V1_PREFIX: str = "/api/v1"
    
    # Database
    MONGODB_URI: str = os.getenv("MONGODB_URI", "mongodb://localhost:27017")
    MONGODB_DB_NAME: str = os.getenv("MONGODB_DB_NAME", "gujarati_panchang")
    
    # Third-party DivineAPI configuration
    DIVINE_API_KEY: str = os.getenv("DIVINE_API_KEY", "")
    DIVINE_API_BASE_URL: str = os.getenv("DIVINE_API_BASE_URL", "https://divineapi.com/api/1.0")
    
    # Default Location (Ahmedabad, Gujarat, India)
    DEFAULT_LAT: float = 23.0225
    DEFAULT_LON: float = 72.5714
    DEFAULT_TIMEZONE: str = "Asia/Kolkata"
    DEFAULT_CITY: str = "Ahmedabad"

    model_config = SettingsConfigDict(env_file=".env", extra="allow")

settings = Settings()
