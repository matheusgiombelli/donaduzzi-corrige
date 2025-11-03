from fastapi import APIRouter, HTTPException, status, Depends

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario
from app.schemas.TurmaSchema import TurmaCreate, TurmaResponse, TurmaUpdate
from app.services.TurmaService import TurmaService
from app.services.DisciplinaService import DisciplinaService

router = APIRouter(prefix="/turmas", tags=["Turmas"])


@router.get("/", response_model=list[TurmaResponse])
async def list_turmas_do_usuario(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Lista todas as turmas das disciplinas do usuário logado."""
    service = TurmaService(db)
    turmas = await service.list_turmas_do_usuario(current_user.id)
    return turmas


@router.get("/disciplina/{disciplina_id}", response_model=list[TurmaResponse])
async def list_turmas_da_disciplina(
    disciplina_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Lista turmas de uma disciplina específica.

    PERMISSÃO: Usuário deve ser dono da disciplina.
    """
    # Verificar se a disciplina pertence ao usuário
    disciplina_service = DisciplinaService(db)
    disciplina = await disciplina_service.get_disciplina_by_id(disciplina_id)

    if not disciplina:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Disciplina {disciplina_id} não encontrada"
        )

    if disciplina.usuario_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não tem permissão para acessar turmas desta disciplina"
        )

    service = TurmaService(db)
    turmas = await service.list_turmas_da_disciplina(disciplina_id)
    return turmas


@router.post("/", response_model=TurmaResponse, status_code=status.HTTP_201_CREATED)
async def create_turma(
    data: TurmaCreate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Cria uma nova turma vinculada a uma disciplina.

    PERMISSÃO: Usuário deve ser dono da disciplina.
    """
    # Verificar se a disciplina pertence ao usuário
    disciplina_service = DisciplinaService(db)
    disciplina = await disciplina_service.get_disciplina_by_id(data.disciplina_id)

    if not disciplina:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Disciplina {data.disciplina_id} não encontrada"
        )

    if disciplina.usuario_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não tem permissão para criar turmas nesta disciplina"
        )

    service = TurmaService(db)
    turma = await service.create_turma(data)
    return turma


@router.get("/{turma_id}", response_model=TurmaResponse)
async def get_turma_by_id(
    turma_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Busca uma turma específica por ID.

    PERMISSÃO: Usuário deve ser dono da disciplina à qual a turma pertence.
    """
    service = TurmaService(db)
    turma = await service.get_turma_by_id(turma_id)

    if not turma:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Turma {turma_id} não encontrada"
        )

    # Verificar se o usuário é dono da disciplina
    disciplina_service = DisciplinaService(db)
    disciplina = await disciplina_service.get_disciplina_by_id(turma.disciplina_id)

    if disciplina and disciplina.usuario_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não tem permissão para acessar esta turma"
        )

    return turma


@router.put("/{turma_id}", response_model=TurmaResponse)
async def update_turma(
    turma_id: int,
    data: TurmaUpdate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Atualiza uma turma existente.

    PERMISSÃO: Usuário deve ser dono da disciplina à qual a turma pertence.
    """
    service = TurmaService(db)
    turma = await service.get_turma_by_id(turma_id)

    if not turma:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Turma {turma_id} não encontrada"
        )

    # Verificar se o usuário é dono da disciplina
    disciplina_service = DisciplinaService(db)
    disciplina = await disciplina_service.get_disciplina_by_id(turma.disciplina_id)

    if disciplina and disciplina.usuario_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não tem permissão para atualizar esta turma"
        )

    turma_atualizada = await service.update_turma(turma_id, data)
    return turma_atualizada


@router.delete("/{turma_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_turma(
    turma_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Desativa uma turma (soft delete).

    PERMISSÃO: Usuário deve ser dono da disciplina à qual a turma pertence.
    """
    service = TurmaService(db)
    turma = await service.get_turma_by_id(turma_id)

    if not turma:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Turma {turma_id} não encontrada"
        )

    # Verificar se o usuário é dono da disciplina
    disciplina_service = DisciplinaService(db)
    disciplina = await disciplina_service.get_disciplina_by_id(turma.disciplina_id)

    if disciplina and disciplina.usuario_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não tem permissão para deletar esta turma"
        )

    await service.delete_turma(turma_id)
