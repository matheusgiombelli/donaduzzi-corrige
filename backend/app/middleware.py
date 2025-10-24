from fastapi import Request, Response, HTTPException, status
from starlette.middleware.base import BaseHTTPMiddleware

from app.database import async_session
from app.login import get_current_user
from app.routers.AuthRoutes import RESTRICTED_PATHS

class AuthMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        if request.method == "OPTIONS":
            response = await call_next(request)
            return response

        if request.url.path not in RESTRICTED_PATHS:
            response = await call_next(request)
            return response

        token = request.headers.get("Authorization")
        if token:
            token = token.replace("Bearer ", "")
            try:
                async with async_session() as db:
                    user = await get_current_user(token=token, db=db)
                    request.state.user = user
            except HTTPException as e:
                return Response(content=e.detail, status_code=e.status_code)
            except Exception as e:
                print(f"Erro no middleware de autenticação: {e}")
                return Response(content="Internal server error", status_code=status.HTTP_500_INTERNAL_SERVER_ERROR)
        else:
            return Response(content="Not authenticated", status_code=status.HTTP_401_UNAUTHORIZED)

        response = await call_next(request)
        return response