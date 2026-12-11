from fastapi import APIRouter

from app.core.config import settings

router = APIRouter(tags=["System"])


@router.get("/", summary="Informations sur le backend")
async def root():
    return {
        "application": "KOTEYO",
        "service": "backend-api",
        "version": settings.app_version,
        "environment": settings.environment,
        "status": "running",
    }


@router.get("/health", summary="Contrôle de santé du backend")
async def health():
    return {
        "status": "healthy",
        "service": "koteyo-api",
        "environment": settings.environment,
    }