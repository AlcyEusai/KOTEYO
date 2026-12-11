from fastapi import APIRouter

from app.api.v1.endpoints import profiles, system


api_router = APIRouter()

api_router.include_router(system.router, prefix="/system")
api_router.include_router(profiles.router)