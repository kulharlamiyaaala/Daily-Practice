from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    SERVICE_NAME: str = "rajesh-cements-ingestion-service"
    PORT: int = 8001
    HOST: str = "0.0.0.0"
    DEBUG: bool = False

    # Database Settings
    DB_HOST: str = "localhost"
    DB_PORT: int = 5432
    DB_USER: str = "postgres"
    DB_PASSWORD: str = "rajesh_cement_pwd2026"
    DB_NAME: str = "rajesh_cements_db"
    DB_POOL_MIN_SIZE: int = 5
    DB_POOL_MAX_SIZE: int = 30

    # Operational Alarm Thresholds
    KILN_TEMP_CRITICAL_C: float = 1485.0
    KILN_TEMP_WARNING_C: float = 1470.0
    RAW_MILL_VIBRATION_CRITICAL: float = 2.80
    RAW_MILL_VIBRATION_WARNING: float = 2.50
    ESP_DUST_LIMIT_MG_NM3: float = 30.0

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore"
    )

    @property
    def database_dsn(self) -> str:
        return f"postgresql://{self.DB_USER}:{self.DB_PASSWORD}@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}"


settings = Settings()
