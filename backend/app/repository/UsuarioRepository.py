from sqlalchemy.future import select
from app.models.UsuarioModel import Usuario
from app.database import async_session

async def criar(usuario_dto):
    async with async_session() as session:
        novo = Usuario(nome=usuario_dto.nome)
        session.add(novo)
        await session.commit()
        await session.refresh(novo)
        return novo

async def listar():
    async with async_session() as session:
        result = await session.execute(select(Usuario))
        return result.scalars().all()
