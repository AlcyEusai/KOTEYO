from uuid import UUID

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models.profile import LocalProfile
from app.schemas.profile import ProfileCreate, ProfileUpdate


def create_profile(
    db: Session,
    data: ProfileCreate,
) -> LocalProfile:
    """Crée une identité locale."""

    profile = LocalProfile(
        handle=data.handle,
        display_name=data.display_name,
        bio=data.bio,
        avatar_path=data.avatar_path,
    )

    db.add(profile)

    try:
        db.commit()
        db.refresh(profile)
    except IntegrityError as exc:
        db.rollback()
        raise ValueError(
            "Ce pseudonyme est déjà utilisé ou les données sont incompatibles."
        ) from exc
    except Exception:
        db.rollback()
        raise

    return profile


def get_profile(
    db: Session,
    profile_id: UUID,
) -> LocalProfile | None:
    """Récupère un profil par son identifiant."""

    return db.scalar(
        select(LocalProfile).where(LocalProfile.id == profile_id)
    )


def update_profile(
    db: Session,
    profile: LocalProfile,
    data: ProfileUpdate,
) -> LocalProfile:
    """Met à jour les champs fournis."""

    changes = data.model_dump(exclude_unset=True)

    for field, value in changes.items():
        setattr(profile, field, value)

    try:
        db.commit()
        db.refresh(profile)
    except IntegrityError as exc:
        db.rollback()
        raise ValueError(
            "Ce pseudonyme est déjà utilisé ou les données sont incompatibles."
        ) from exc
    except Exception:
        db.rollback()
        raise

    return profile


def set_profile_active(
    db: Session,
    profile: LocalProfile,
    is_active: bool,
) -> LocalProfile:
    """Active ou désactive un profil sans supprimer ses données."""

    if profile.is_active == is_active:
        return profile

    profile.is_active = is_active

    try:
        db.commit()
        db.refresh(profile)
    except Exception:
        db.rollback()
        raise

    return profile