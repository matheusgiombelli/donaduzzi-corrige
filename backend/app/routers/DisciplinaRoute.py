from fastapi import APIRouter, HTTPException, status, Depends
from pydantic import BaseModel

from app.database import db_dependency
from app.login import get_current_user
from app.models.UsuarioModel import Usuario, TipoUsuarioEnum
from app.schemas.DisciplinaSchema import DisciplinaResponse
from app.services.DisciplinaService import DisciplinaService

router = APIRouter(prefix="/disciplinas", tags=["Disciplinas"])


class DisciplinaCreateRequest(BaseModel):
    """Schema para criar disciplina (apenas nome, usuario_id vem do token)."""
    nome: str


@router.get("/", response_model=list[DisciplinaResponse])
async def list_disciplinas(
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Lista disciplinas atribuídas ao professor logado (apenas as que ele ministra)."""
    service = DisciplinaService(db)
    disciplinas = await service.list_disciplinas_do_usuario(current_user.id)
    return disciplinas


@router.post("/", response_model=DisciplinaResponse, status_code=status.HTTP_201_CREATED)
async def create_disciplina(
    data: DisciplinaCreateRequest,
    db: db_dependency,
    current_user: Usuario = Depends(get_current_user)
):
    """Cria uma nova disciplina vinculada ao usuário logado.

    PERMISSÃO: Apenas coordenadores podem criar disciplinas.
    """
    # Verificar se o usuário é coordenador
    if current_user.tipo_usuario != TipoUsuarioEnum.coordenador:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Apenas coordenadores podem criar disciplinas"
        )

    service = DisciplinaService(db)
    disciplina = await service.create_disciplina(
        nome=data.nome,
        usuario_id=current_user.id
    )
    return disciplina
