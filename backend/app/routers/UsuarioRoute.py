from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from app.database import get_db
from app.schemas.UsuarioSchema import UsuarioCreate, UsuarioRead
from app.services.UsuarioService import UserService

router = APIRouter()

@router.get("/", response_model=list[UsuarioRead])
async def get_users(db: AsyncSession = Depends(get_db)):
    service = UserService(db)
    return await service.get_all_users()

@router.post("/", response_model=UsuarioRead)
async def create_user(
    user_data: UsuarioCreate,
    db: AsyncSession = Depends(get_db)
):
    service = UserService(db)
    return await service.create_user(user_data)

@router.get("/{user_id}", response_model=UsuarioRead)
async def get_user(user_id: int, db: AsyncSession = Depends(get_db)):
    service = UserService(db)
    user = await service.get_user_by_id(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    return user




# from fastapi import APIRouter
# from pydantic import BaseModel
# from app.repositories import usuario_repo

# router = APIRouter(prefix="/usuarios", tags=["usuarios"])

# class UsuarioCreate(BaseModel):
#     nome: str

# @router.post("/")
# async def criar_usuario(usuario: UsuarioCreate):
#     return await usuario_repo.criar(usuario)

# @router.get("/")
# async def listar_usuarios():
#     return await usuario_repo.listar()
