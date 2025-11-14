from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from typing import Optional

from app.models.QuestaoModel import Questao, TipoQuestaoEnum, NivelPesoEnum
from app.models.DisciplinaModel import Disciplina
from app.models.AlternativaModel import Alternativa
from app.models.QuestaoAlternativasModel import QuestaoAlternativas
from app.schemas.QuestaoSchema import QuestaoCreate


class QuestaoService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def list_questoes(
        self,
        disciplina_id: Optional[int] = None,
        tipo_questao: Optional[TipoQuestaoEnum] = None,
        nivel_peso: Optional[NivelPesoEnum] = None,
        skip: int = 0,
        limit: int = 100
    ):
        """Lista questões com filtros opcionais."""
        query = select(Questao)

        if disciplina_id:
            query = query.where(Questao.disciplina_id == disciplina_id)
        if tipo_questao:
            query = query.where(Questao.tipo_questao == tipo_questao)
        if nivel_peso:
            query = query.where(Questao.nivel_peso == nivel_peso)

        query = query.offset(skip).limit(limit)

        result = await self.db.execute(query)
        return result.scalars().all()

    async def get_questao_by_id(self, questao_id: int):
        """Busca uma questão específica por ID."""
        result = await self.db.execute(
            select(Questao)
            .where(Questao.id == questao_id)
        )
        return result.scalar_one_or_none()

    async def create_questao(self, data: QuestaoCreate):
        """Cria uma nova questão."""
        # Validar se a disciplina existe
        disciplina_result = await self.db.execute(
            select(Disciplina).where(Disciplina.id == data.disciplina_id)
        )
        disciplina = disciplina_result.scalar_one_or_none()

        if not disciplina:
            return None  # Disciplina não encontrada

        # Criar questão
        questao = Questao(
            titulo=data.titulo,
            enunciado=data.enunciado,
            imagem_url=data.imagem_url,
            disciplina_id=data.disciplina_id,
            tipo_questao=data.tipo_questao,
            nivel_peso=data.nivel_peso,
            numero_linhas=data.numero_linhas
        )

        self.db.add(questao)
        await self.db.commit()
        await self.db.refresh(questao)

        # Criar alternativas se fornecidas
        if data.alternativas:
            for alt_data in data.alternativas:
                # Criar registro na tabela alternativa (apenas texto)
                alternativa = Alternativa(texto=alt_data.texto)
                self.db.add(alternativa)
                await self.db.flush()  # Flush para obter o ID da alternativa

                # Criar ligação na tabela questao_alternativas
                questao_alternativa = QuestaoAlternativas(
                    questao_id=questao.id,
                    alternativa_id=alternativa.id,
                    ordem=alt_data.ordem,
                    correta=alt_data.correta
                )
                self.db.add(questao_alternativa)

            await self.db.commit()
            await self.db.refresh(questao)

        return questao
