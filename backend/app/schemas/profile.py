from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator


class ProfileCreate(BaseModel):
    """Données nécessaires à la création d'une identité locale."""

    model_config = ConfigDict(extra="forbid")

    handle: str = Field(
        min_length=3,
        max_length=30,
        pattern=r"^[a-zA-Z0-9_]+$",
    )

    display_name: str = Field(
        min_length=1,
        max_length=60,
    )

    bio: str | None = Field(default=None, max_length=500)
    avatar_path: str | None = Field(default=None, max_length=500)

    @field_validator("handle", mode="before")
    @classmethod
    def normalize_handle(cls, value):
        if isinstance(value, str):
            return value.strip().lower()
        return value

    @field_validator("display_name", mode="before")
    @classmethod
    def normalize_display_name(cls, value):
        if isinstance(value, str):
            return value.strip()
        return value


class ProfileUpdate(BaseModel):
    """Champs modifiables d'une identité locale."""

    model_config = ConfigDict(extra="forbid")

    handle: str | None = Field(
        default=None,
        min_length=3,
        max_length=30,
        pattern=r"^[a-zA-Z0-9_]+$",
    )

    display_name: str | None = Field(
        default=None,
        min_length=1,
        max_length=60,
    )

    bio: str | None = Field(default=None, max_length=500)
    avatar_path: str | None = Field(default=None, max_length=500)

    @field_validator("handle", mode="before")
    @classmethod
    def normalize_handle(cls, value):
        if value is None:
            raise ValueError("Le pseudonyme ne peut pas être nul.")
        if isinstance(value, str):
            return value.strip().lower()
        return value

    @field_validator("display_name", mode="before")
    @classmethod
    def normalize_display_name(cls, value):
        if value is None:
            raise ValueError("Le nom d'affichage ne peut pas être nul.")
        if isinstance(value, str):
            return value.strip()
        return value



    @model_validator(mode="after")
    def require_at_least_one_field(self):
        if not self.model_fields_set:
            raise ValueError(
                "Au moins un champ doit être fourni pour modifier le profil."
            )
        return self
class ProfileRead(BaseModel):
    """Représentation publique du profil local."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    handle: str
    display_name: str
    bio: str | None
    avatar_path: str | None
    is_active: bool
    created_at: datetime
    updated_at: datetime