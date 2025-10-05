from fastapi import APIRouter

from app.routers.HealthRoutes import health_router
from app.login import login_router

api_router = APIRouter(prefix="/api")

api_router.include_router(
    health_router
)

api_router.include_router(
    login_router,
    tags=["Login"]
)