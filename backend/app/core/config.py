from functools import lru_cache
from pathlib import Path
from typing import Literal
from urllib.parse import urlsplit

from pydantic import field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


BACKEND_DIR = Path(__file__).resolve().parents[2]
ENV_FILE = BACKEND_DIR / ".env"
DEFAULT_DATABASE_URL = (
    "sqlite:///" + (BACKEND_DIR / "koteyo.db").as_posix()
)


class Settings(BaseSettings):
    """Configuration centralisee du backend KOTEYO."""

    model_config = SettingsConfigDict(
        env_file=ENV_FILE,
        env_file_encoding="utf-8",
        env_prefix="KOTEYO_",
        extra="ignore",
    )

    app_name: str = "KOTEYO API"
    app_version: str = "0.1.0"
    environment: Literal["development", "testing", "production"] = "development"
    debug: bool = False
    api_v1_prefix: str = "/api/v1"

    database_url: str = DEFAULT_DATABASE_URL

    cors_origins: list[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "http://localhost:5000",
    ]

    @field_validator("environment", mode="before")
    @classmethod
    def normalize_environment(cls, value):
        if isinstance(value, str):
            return value.strip().lower()
        return value

    @field_validator("cors_origins")
    @classmethod
    def validate_cors_origins(cls, origins):
        normalized = []

        for origin in origins:
            if not isinstance(origin, str) or not origin.strip():
                raise ValueError("Chaque origine CORS doit etre une URL valide.")

            origin = origin.strip().rstrip("/")

            if "*" in origin:
                raise ValueError("Les origines CORS generiques sont interdites.")

            parsed = urlsplit(origin)

            if (
                parsed.scheme not in ("http", "https")
                or not parsed.netloc
                or parsed.path
                or parsed.query
                or parsed.fragment
            ):
                raise ValueError("Une origine CORS doit etre une origine HTTP(S) valide.")

            normalized.append(origin)

        return normalized

    @model_validator(mode="after")
    def validate_production_security(self):
        if self.environment == "production":
            if self.debug:
                raise ValueError("Le mode debug est interdit en production.")

            for origin in self.cors_origins:
                if not origin.startswith("https://"):
                    raise ValueError(
                        "Les origines CORS de production doivent utiliser HTTPS."
                    )

        return self


@lru_cache
def get_settings() -> Settings:
    """Retourne une instance unique des parametres."""
    return Settings()


settings = get_settings()