from pydantic import BaseModel
from typing import Dict


class QuestaoTipoStats(BaseModel):
    """Estatísticas de questões por tipo"""
    multipla_escolha: int
    dissertativa: int


class QuestaoPesoStats(BaseModel):
    """Estatísticas de questões por nível de dificuldade"""
    baixo: int
    medio: int
    alto: int


class QuestaoUsoStats(BaseModel):
    """Estatísticas de questões usadas em provas"""
    usadas: int
    nao_usadas: int


class QuestaoEstatisticasResponse(BaseModel):
    """Resposta com estatísticas agregadas de questões por disciplina"""
    disciplina_id: int
    total_questoes: int
    por_tipo: QuestaoTipoStats
    por_peso: QuestaoPesoStats
    por_uso: QuestaoUsoStats

    class Config:
        from_attributes = True
