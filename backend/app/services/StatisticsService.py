from sqlalchemy import select, func
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.models.ProvaModel import Prova
from app.models.ProvasTurmaModel import ProvaTurma
from app.models.TurmaModel import Turma
from app.models.DisciplinaModel import Disciplina
from app.schemas.StatisticsSchema import ProvasPorDisciplinaResponse, DisciplinaStatItem


class StatisticsService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def get_provas_por_disciplina(self, professor_id: int) -> ProvasPorDisciplinaResponse:
        """
        Retorna estatísticas de provas por disciplina para um professor.

        Conta apenas a primeira variação de cada grupo de provas (variacao_numero=1)
        ou provas sem variações (grupo_prova_id NULL).
        """
        # Query para contar provas por disciplina
        # Join: Prova → ProvaTurma → Turma → Disciplina
        query = (
            select(
                Disciplina.nome.label("disciplina_nome"),
                func.count(Prova.id).label("total_provas")
            )
            .select_from(Prova)
            .join(ProvaTurma, Prova.id == ProvaTurma.prova_id)
            .join(Turma, ProvaTurma.turma_id == Turma.id)
            .join(Disciplina, Turma.disciplina_id == Disciplina.id)
            .where(Prova.professor_id == professor_id)
            # Contar apenas primeira variação ou provas sem variações
            .where(
                (Prova.variacao_numero == 1) | (Prova.grupo_prova_id == None)
            )
            .group_by(Disciplina.nome)
            .order_by(Disciplina.nome)
        )

        result = await self.db.execute(query)
        rows = result.all()

        # Construir lista de items
        items = []
        total_geral = 0
        for row in rows:
            items.append(
                DisciplinaStatItem(
                    disciplina_nome=row.disciplina_nome,
                    total_provas=row.total_provas
                )
            )
            total_geral += row.total_provas

        return ProvasPorDisciplinaResponse(
            titulo="Provas por Disciplina",
            items=items,
            total_geral=total_geral
        )
