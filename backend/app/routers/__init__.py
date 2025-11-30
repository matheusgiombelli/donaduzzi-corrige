from fastapi import APIRouter

from app.routers.HealthRoute import health_router
from app.login import login_router
from app.routers.QuestaoRoute import router as questao_router
from app.routers.DisciplinaRoute import router as disciplina_router
from app.routers.TurmaRoute import router as turma_router
from app.routers.ProvaRoute import router as prova_router
from app.routers.StatisticsRoute import router as statistics_router

api_router = APIRouter(prefix="/api")

api_router.include_router(
    health_router
)

api_router.include_router(
    login_router,
    tags=["Login"]
)

api_router.include_router(
    questao_router
)

api_router.include_router(
    disciplina_router
)

api_router.include_router(
    turma_router
)

api_router.include_router(
    prova_router
)

api_router.include_router(
    statistics_router
)