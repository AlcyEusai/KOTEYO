from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.api import api_router
from app.api.v1.endpoints.system import router as system_router
from app.core.config import settings

app = FastAPI(
    title=settings.app_name,
    description="Backend officiel de la plateforme sociale KOTEYO.",
    version=settings.app_version,
    debug=settings.debug,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST", "PATCH"],
    allow_headers=["Accept", "Content-Type"],
)

# Routes historiques conservées pour compatibilité.
app.include_router(system_router)

# Routes versionnées de l'API.
app.include_router(
    api_router,
    prefix=settings.api_v1_prefix,
)