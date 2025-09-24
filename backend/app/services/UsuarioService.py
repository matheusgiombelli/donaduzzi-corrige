from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.UsuarioModel import Usuario
from app.schemas.UsuarioSchema import UsuarioCreate, UsuarioRead
from app.login import get_password_hash  # Import password hashing function

class UserService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_all_users(self):
        result = await self.db.execute(select(Usuario))
        return result.scalars().all()

    async def create_user(self, user_data: UsuarioCreate):
        # Hash password before saving
        hashed_password = get_password_hash(user_data.senha)
        user = Usuario(
            nome=user_data.nome,
            email=user_data.email,
            senha=hashed_password,
            tipo_usuario=user_data.tipo_usuario
        )
        self.db.add(user)
        await self.db.commit()
        await self.db.refresh(user)
        return user

    async def get_user_by_id(self, user_id: int):
        result = await self.db.execute(
            select(Usuario).where(Usuario.id == user_id)
        )
        return result.scalars().first()