from fastapi import APIRouter, HTTPException, status, Depends
from typing import Optional

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario
from app.models.QuestaoModel import TipoQuestaoEnum, NivelPesoEnum
from app.schemas.QuestaoSchema import QuestaoCreate, QuestaoResponse
from app.schemas.QuestaoEstatisticasSchema import QuestaoEstatisticasResponse
from app.repository import QuestaoRepository
from app.services.QuestaoService import QuestaoService

router = APIRouter(prefix="/questoes", tags=["Questões"])


@router.get("/", response_model=list[QuestaoResponse])
async def list_questoes(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user),
    disciplina_id: Optional[int] = None,
    tipo_questao: Optional[TipoQuestaoEnum] = None,
    nivel_peso: Optional[NivelPesoEnum] = None,
    skip: int = 0,
    limit: int = 100
):
    """Lista questões com filtros opcionais."""
    service = QuestaoService(db)
    questoes = await service.list_questoes(
        disciplina_id=disciplina_id,
        tipo_questao=tipo_questao,
        nivel_peso=nivel_peso,
        skip=skip,
        limit=limit
    )
    return questoes


@router.get("/disciplina/{disciplina_id}/estatisticas", response_model=QuestaoEstatisticasResponse)
async def get_estatisticas_disciplina(
    disciplina_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Retorna estatísticas de questões para uma disciplina específica."""
    estatisticas = await QuestaoRepository.get_estatisticas_por_disciplina(db, disciplina_id)
    return estatisticas


@router.get("/{questao_id}", response_model=QuestaoResponse)
async def get_questao(
    questao_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Busca uma questão específica por ID."""
    service = QuestaoService(db)
    questao = await service.get_questao_by_id(questao_id)

    if not questao:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Questão com ID {questao_id} não encontrada"
        )

    return questao


@router.post("/", response_model=QuestaoResponse, status_code=status.HTTP_201_CREATED)
async def create_questao(
    data: QuestaoCreate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Cria uma nova questão."""
    service = QuestaoService(db)
    questao = await service.create_questao(data)

    if not questao:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Disciplina com ID {data.disciplina_id} não encontrada"
        )

    return questao
