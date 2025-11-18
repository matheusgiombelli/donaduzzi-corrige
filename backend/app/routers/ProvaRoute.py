from fastapi import APIRouter, HTTPException, status, Depends
from typing import Optional

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario
from app.schemas.ProvaSchema import ProvaCreate, ProvaResponse, ProvaUpdate
from app.services.ProvaService import ProvaService

router = APIRouter(prefix="/provas", tags=["Provas"])


@router.get("/", response_model=list[ProvaResponse])
async def list_provas(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user),
    turma_id: Optional[int] = None,
    skip: int = 0,
    limit: int = 100
):
    """Lista provas com filtros opcionais."""
    service = ProvaService(db)
    provas = await service.list_provas(
        turma_id=turma_id,
        skip=skip,
        limit=limit
    )
    return provas


@router.get("/{prova_id}", response_model=ProvaResponse)
async def get_prova(
    prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Busca uma prova específica por ID."""
    service = ProvaService(db)
    prova = await service.get_prova_by_id(prova_id)

    if not prova:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Prova com ID {prova_id} não encontrada"
        )

    return prova


@router.post("/", response_model=ProvaResponse, status_code=status.HTTP_201_CREATED)
async def create_prova(
    data: ProvaCreate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Cria uma nova prova com questões e turma."""
    service = ProvaService(db)

    try:
        prova = await service.create_prova(data)
        return prova
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.put("/{prova_id}", response_model=ProvaResponse)
async def update_prova(
    prova_id: int,
    data: ProvaUpdate,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Atualiza uma prova existente."""
    service = ProvaService(db)

    try:
        prova = await service.update_prova(prova_id, data)

        if not prova:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Prova com ID {prova_id} não encontrada"
            )

        return prova
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )


@router.delete("/{prova_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_prova(
    prova_id: int,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Deleta uma prova."""
    service = ProvaService(db)
    deleted = await service.delete_prova(prova_id)

    if not deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Prova com ID {prova_id} não encontrada"
        )

    return None
