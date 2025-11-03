from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.TurmaModel import Turma
from app.schemas.TurmaSchema import TurmaCreate, TurmaUpdate


class TurmaService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def list_turmas_da_disciplina(self, disciplina_id: int):
        """Lista turmas de uma disciplina específica (apenas ativas)."""
        result = await self.db.execute(
            select(Turma)
            .where(Turma.disciplina_id == disciplina_id)
            .where(Turma.ativo == True)
            .order_by(Turma.ano.desc(), Turma.semestre.desc(), Turma.nome)
        )
        return result.scalars().all()

    async def list_turmas_do_usuario(self, usuario_id: int):
        """Lista todas as turmas das disciplinas do usuário (apenas ativas)."""
        from app.models.DisciplinaModel import Disciplina

        result = await self.db.execute(
            select(Turma)
            .join(Disciplina, Turma.disciplina_id == Disciplina.id)
            .where(Disciplina.usuario_id == usuario_id)
            .where(Turma.ativo == True)
            .where(Disciplina.ativo == True)
            .order_by(Turma.ano.desc(), Turma.semestre.desc(), Turma.nome)
        )
        return result.scalars().all()

    async def create_turma(self, data: TurmaCreate):
        """Cria uma nova turma vinculada a uma disciplina."""
        turma = Turma(
            nome=data.nome,
            ano=data.ano,
            semestre=data.semestre,
            disciplina_id=data.disciplina_id,
            ativo=data.ativo
        )

        self.db.add(turma)
        await self.db.commit()
        await self.db.refresh(turma)
        return turma

    async def get_turma_by_id(self, turma_id: int):
        """Busca uma turma específica por ID."""
        result = await self.db.execute(
            select(Turma).where(Turma.id == turma_id)
        )
        return result.scalar_one_or_none()

    async def update_turma(self, turma_id: int, data: TurmaUpdate):
        """Atualiza uma turma existente."""
        turma = await self.get_turma_by_id(turma_id)
        if not turma:
            return None

        # Atualiza apenas os campos fornecidos
        update_data = data.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(turma, field, value)

        await self.db.commit()
        await self.db.refresh(turma)
        return turma

    async def delete_turma(self, turma_id: int):
        """Desativa uma turma (soft delete)."""
        turma = await self.get_turma_by_id(turma_id)
        if not turma:
            return None

        turma.ativo = False
        await self.db.commit()
        return turma
