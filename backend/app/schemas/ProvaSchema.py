from pydantic import BaseModel, field_validator
from typing import Optional, List
from datetime import date

class QuestaoProvaCreate(BaseModel):
    questao_id: int
    ordem_questao: int
    nivel_peso_personalizado: Optional[str] = None

    @field_validator('ordem_questao')
    @classmethod
    def validate_ordem(cls, v):
        if v <= 0:
            raise ValueError('Ordem da questão deve ser maior que 0')
        return v

class ProvaCreate(BaseModel):
    data_aplicacao: Optional[date] = None
    turma_id: int
    questoes: List[QuestaoProvaCreate]
    numero_variacoes: int = 1  # Número de variações a criar (1 = sem variações)

    @field_validator('questoes')
    @classmethod
    def validate_questoes(cls, v):
        if not v or len(v) == 0:
            raise ValueError('Prova deve ter pelo menos 1 questão')
        # Validar ordens únicas
        ordens = [q.ordem_questao for q in v]
        if len(ordens) != len(set(ordens)):
            raise ValueError('Ordens das questões devem ser únicas')
        return v

    @field_validator('numero_variacoes')
    @classmethod
    def validate_numero_variacoes(cls, v):
        if v < 1 or v > 10:
            raise ValueError('Número de variações deve estar entre 1 e 10')
        return v

class QuestaoProvaResponse(BaseModel):
    id: int
    questao_id: int
    ordem_questao: int
    nivel_peso_personalizado: Optional[str] = None
    valor_bruto: float  # Valor bruto da questão na prova
    questao: dict  # QuestaoResponse simplificado

    class Config:
        from_attributes = True

class ProvaResponse(BaseModel):
    id: int
    data_aplicacao: Optional[date] = None
    disciplina_nome: str
    turma_nome: str
    questoes: List[QuestaoProvaResponse] = []
    grupo_prova_id: Optional[str] = None
    variacao_numero: int = 1
    total_variacoes: int = 1  # Total de variações no grupo

    class Config:
        from_attributes = True

class ProvaUpdate(BaseModel):
    data_aplicacao: Optional[date] = None

# Schemas para cálculo de nota normalizada
class QuestaoCalculoResponse(BaseModel):
    questao_id: int
    titulo: str
    tipo_questao: str
    nivel_peso: str
    valor_bruto: float

class ProvaCalculoResponse(BaseModel):
    prova_id: int
    questoes: List[QuestaoCalculoResponse]
    total_bruto_possivel: float
    fator_normalizacao: float  # 10 / total_bruto_possivel

# Schema para edição de questões em prova existente
class QuestaoProvaUpdate(BaseModel):
    ordem_questao: Optional[int] = None
    nivel_peso_personalizado: Optional[str] = None