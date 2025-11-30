from fastapi import APIRouter, Depends

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario
from app.schemas.StatisticsSchema import ProvasPorDisciplinaResponse
from app.services.StatisticsService import StatisticsService

router = APIRouter(prefix="/statistics", tags=["Statistics"])


@router.get("/provas-por-disciplina", response_model=ProvasPorDisciplinaResponse)
async def get_provas_por_disciplina(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """
    Retorna estatísticas de provas por disciplina para o professor logado.

    Conta apenas a primeira variação de cada grupo de provas ou provas sem variações.
    Ideal para exibição em gráficos e dashboards.
    """
    service = StatisticsService(db)
    return await service.get_provas_por_disciplina(professor_id=current_user.id)
