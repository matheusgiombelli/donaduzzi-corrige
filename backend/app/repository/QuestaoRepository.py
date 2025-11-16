from sqlalchemy import select, func
from sqlalchemy.ext.asyncio import AsyncSession
from app.models.QuestaoModel import Questao
from app.models.QuestoesProvaModel import QuestoesProva
from app.schemas.QuestaoEstatisticasSchema import (
    QuestaoEstatisticasResponse,
    QuestaoTipoStats,
    QuestaoPesoStats,
    QuestaoUsoStats
)


async def get_estatisticas_por_disciplina(
    db: AsyncSession,
    disciplina_id: int
) -> QuestaoEstatisticasResponse:
    """
    Retorna estatísticas agregadas de questões para uma disciplina específica.

    Calcula:
    - Total de questões
    - Distribuição por tipo (múltipla escolha vs dissertativa)
    - Distribuição por nível de dificuldade (baixo, médio, alto)
    - Questões usadas vs não usadas em provas
    """

    # Total de questões da disciplina
    total_result = await db.execute(
        select(func.count(Questao.id))
        .where(Questao.disciplina_id == disciplina_id)
    )
    total_questoes = total_result.scalar() or 0

    # Estatísticas por tipo
    multipla_escolha_result = await db.execute(
        select(func.count(Questao.id))
        .where(
            Questao.disciplina_id == disciplina_id,
            Questao.tipo_questao == 'multipla_escolha'
        )
    )
    multipla_escolha = multipla_escolha_result.scalar() or 0

    dissertativa_result = await db.execute(
        select(func.count(Questao.id))
        .where(
            Questao.disciplina_id == disciplina_id,
            Questao.tipo_questao == 'dissertativa'
        )
    )
    dissertativa = dissertativa_result.scalar() or 0

    # Estatísticas por nível de dificuldade
    baixo_result = await db.execute(
        select(func.count(Questao.id))
        .where(
            Questao.disciplina_id == disciplina_id,
            Questao.nivel_peso == 'baixo'
        )
    )
    baixo = baixo_result.scalar() or 0

    medio_result = await db.execute(
        select(func.count(Questao.id))
        .where(
            Questao.disciplina_id == disciplina_id,
            Questao.nivel_peso == 'medio'
        )
    )
    medio = medio_result.scalar() or 0

    alto_result = await db.execute(
        select(func.count(Questao.id))
        .where(
            Questao.disciplina_id == disciplina_id,
            Questao.nivel_peso == 'alto'
        )
    )
    alto = alto_result.scalar() or 0

    # Estatísticas de uso em provas
    # Questões que estão em pelo menos uma prova
    usadas_result = await db.execute(
        select(func.count(func.distinct(QuestoesProva.questao_id)))
        .select_from(QuestoesProva)
        .join(Questao, QuestoesProva.questao_id == Questao.id)
        .where(Questao.disciplina_id == disciplina_id)
    )
    usadas = usadas_result.scalar() or 0

    # Questões não usadas = total - usadas
    nao_usadas = total_questoes - usadas

    return QuestaoEstatisticasResponse(
        disciplina_id=disciplina_id,
        total_questoes=total_questoes,
        por_tipo=QuestaoTipoStats(
            multipla_escolha=multipla_escolha,
            dissertativa=dissertativa
        ),
        por_peso=QuestaoPesoStats(
            baixo=baixo,
            medio=medio,
            alto=alto
        ),
        por_uso=QuestaoUsoStats(
            usadas=usadas,
            nao_usadas=nao_usadas
        )
    )
