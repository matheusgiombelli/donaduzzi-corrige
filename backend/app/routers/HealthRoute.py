from fastapi import APIRouter, status
from fastapi.responses import JSONResponse
from sqlalchemy import text

from app.database import get_db

health_router = APIRouter()

@health_router.get("/health", tags=["Health"])
async def health_check():
    try:
        async for db in get_db():
            await db.execute(text("SELECT 1"))
        return JSONResponse(content={"status": "ok"}, status_code=status.HTTP_200_OK)
    except Exception as e:
        return JSONResponse(content={"status": "error", "detail": str(e)}, status_code=status.HTTP_503_SERVICE_UNAVAILABLE)
