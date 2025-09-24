from fastapi import APIRouter
from pydantic import BaseModel
from app.repositories import usuario_repo

router = APIRouter(prefix="/usuarios", tags=["usuarios"])

class UsuarioCreate(BaseModel):
    nome: str

@router.post("/")
async def criar_usuario(usuario: UsuarioCreate):
    return await usuario_repo.criar(usuario)

@router.get("/")
async def listar_usuarios():
    return await usuario_repo.listar()
