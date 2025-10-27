from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.DisciplinaModel import Disciplina
from app.schemas.DisciplinaSchema import DisciplinaCreate


class DisciplinaService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def list_disciplinas_do_usuario(self, usuario_id: int):
        """Lista disciplinas atribuídas ao professor (apenas as que ele ministra)."""
        result = await self.db.execute(
            select(Disciplina)
            .where(Disciplina.usuario_id == usuario_id)
            .where(Disciplina.ativo == True)
        )
        return result.scalars().all()

    async def create_disciplina(self, nome: str, usuario_id: int):
        """Cria uma nova disciplina vinculada ao usuário."""
        disciplina = Disciplina(
            nome=nome,
            usuario_id=usuario_id,
            ativo=True
        )

        self.db.add(disciplina)
        await self.db.commit()
        await self.db.refresh(disciplina)
        return disciplina

    async def get_disciplina_by_id(self, disciplina_id: int):
        """Busca uma disciplina específica por ID."""
        result = await self.db.execute(
            select(Disciplina).where(Disciplina.id == disciplina_id)
        )
        return result.scalar_one_or_none()
