"""
Serviço para cálculo de notas normalizadas.

Este módulo é responsável por calcular:
- Total bruto possível de uma prova
- Nota final de um aluno (sempre normalizada para 10 pontos)
- Detalhamento de pontuação por questão
"""

from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from typing import Optional, Dict, List

from app.models.RespostaModel import Resposta
from app.models.QuestoesProvaModel import QuestoesProva
from app.models.QuestaoModel import Questao, TipoQuestaoEnum
from app.constants.calculo_prova import VALOR_TOTAL_PROVA


class NotaService:
    """Serviço para cálculo de notas normalizadas."""

    def __init__(self, db: AsyncSession):
        self.db = db

    async def calcular_total_bruto_prova(self, prova_id: int) -> float:
        """
        Calcula o total bruto possível da prova (soma dos valores brutos de todas as questões).

        Args:
            prova_id: ID da prova

        Returns:
            Total bruto possível (float)
        """
        result = await self.db.execute(
            select(QuestoesProva).where(QuestoesProva.prova_id == prova_id)
        )
        questoes_prova = result.scalars().all()
        return sum(float(qp.valor_bruto) for qp in questoes_prova)

    async def calcular_nota_final_aluno(
        self, prova_id: int, matricula_aluno: str
    ) -> Dict:
        """
        Calcula a nota final do aluno na prova (sempre normalizada para 10).

        Fórmula:
        - Pontuação bruta = Σ (valor_bruto × fração_acerto)
        - Nota final = (pontuação_bruta / total_bruto_possível) × 10

        Para questões objetivas:
        - fração_acerto = 1.0 se acertou, 0.0 se errou

        Para questões dissertativas:
        - fração_acerto = nota_questao / 10.0 (nota está em escala 0-10)

        Args:
            prova_id: ID da prova
            matricula_aluno: Matrícula do aluno

        Returns:
            Dict com:
            - nota_final: float (0-10)
            - pontuacao_bruta_aluno: float
            - total_bruto_possivel: float
            - fator_normalizacao: float
            - detalhes_questoes: List[Dict] (detalhamento por questão)
        """
        # 1. Buscar todas as respostas do aluno nesta prova
        result = await self.db.execute(
            select(Resposta)
            .where(Resposta.prova_id == prova_id)
            .where(Resposta.matricula_aluno == matricula_aluno)
            .options(selectinload(Resposta.questoes_prova))
        )
        respostas = result.scalars().all()

        if not respostas:
            return {
                "nota_final": 0.0,
                "pontuacao_bruta_aluno": 0.0,
                "total_bruto_possivel": 0.0,
                "fator_normalizacao": 0.0,
                "detalhes_questoes": [],
            }

        # 2. Calcular total bruto possível
        total_bruto_possivel = await self.calcular_total_bruto_prova(prova_id)

        # 3. Calcular pontuação bruta do aluno
        pontuacao_bruta_aluno = 0.0
        detalhes_questoes: List[Dict] = []

        for resposta in respostas:
            questao_prova = resposta.questoes_prova
            valor_bruto_questao = float(questao_prova.valor_bruto)

            # Buscar tipo da questão
            questao = await self.db.get(Questao, questao_prova.questao_id)

            if not questao:
                continue

            # Calcular fração de acerto
            if questao.tipo_questao == TipoQuestaoEnum.multipla_escolha:
                # Objetiva: 1 se acertou, 0 se errou
                fracao_acerto = 1.0 if resposta.acertou else 0.0
            else:
                # Dissertativa: nota_questao está em escala 0-10
                fracao_acerto = (
                    float(resposta.nota_questao) / 10.0 if resposta.nota_questao else 0.0
                )

            pontos_obtidos = valor_bruto_questao * fracao_acerto
            pontuacao_bruta_aluno += pontos_obtidos

            detalhes_questoes.append(
                {
                    "questao_id": questao.id,
                    "titulo": questao.titulo,
                    "tipo": questao.tipo_questao.value,
                    "valor_bruto": valor_bruto_questao,
                    "fracao_acerto": round(fracao_acerto, 2),
                    "pontos_obtidos": round(pontos_obtidos, 2),
                }
            )

        # 4. Normalizar para 10
        fator_normalizacao = (
            VALOR_TOTAL_PROVA / total_bruto_possivel if total_bruto_possivel > 0 else 0
        )
        nota_final = pontuacao_bruta_aluno * fator_normalizacao

        # Arredondar para 2 casas decimais
        nota_final = round(nota_final, 2)

        return {
            "nota_final": nota_final,
            "pontuacao_bruta_aluno": round(pontuacao_bruta_aluno, 2),
            "total_bruto_possivel": round(total_bruto_possivel, 2),
            "fator_normalizacao": round(fator_normalizacao, 4),
            "detalhes_questoes": detalhes_questoes,
        }
