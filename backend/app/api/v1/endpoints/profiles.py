from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.schemas.profile import ProfileCreate, ProfileRead, ProfileUpdate
from app.services.profile_service import (
    create_profile,
    get_profile,
    update_profile,
    set_profile_active,
)


router = APIRouter(
    prefix="/profiles",
    tags=["Profiles"],
)


@router.post(
    "/",
    response_model=ProfileRead,
    status_code=status.HTTP_201_CREATED,
    summary="Créer une identité locale",
)
def create_local_profile(
    data: ProfileCreate,
    db: Session = Depends(get_db),
):
    try:
        return create_profile(db, data)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(exc),
        ) from exc


@router.get(
    "/{profile_id}",
    response_model=ProfileRead,
    summary="Consulter une identité locale",
)
def read_local_profile(
    profile_id: UUID,
    db: Session = Depends(get_db),
):
    profile = get_profile(db, profile_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profil introuvable.",
        )

    return profile


@router.patch(
    "/{profile_id}",
    response_model=ProfileRead,
    summary="Modifier une identité locale",
)
def edit_local_profile(
    profile_id: UUID,
    data: ProfileUpdate,
    db: Session = Depends(get_db),
):
    profile = get_profile(db, profile_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profil introuvable.",
        )

    if not profile.is_active:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ce profil est désactivé. Réactivez-le avant de le modifier.",
        )

    try:
        return update_profile(db, profile, data)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(exc),
        ) from exc

@router.post(
    "/{profile_id}/deactivate",
    response_model=ProfileRead,
    summary="Désactiver une identité locale",
)
def deactivate_local_profile(
    profile_id: UUID,
    db: Session = Depends(get_db),
):
    profile = get_profile(db, profile_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profil introuvable.",
        )

    return set_profile_active(db, profile, False)


@router.post(
    "/{profile_id}/activate",
    response_model=ProfileRead,
    summary="Réactiver une identité locale",
)
def activate_local_profile(
    profile_id: UUID,
    db: Session = Depends(get_db),
):
    profile = get_profile(db, profile_id)

    if profile is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Profil introuvable.",
        )

    return set_profile_active(db, profile, True)