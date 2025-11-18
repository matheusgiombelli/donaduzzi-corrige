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
    valor_total: float
    peso_multipla_escolha: float
    peso_dissertativa: float
    data_aplicacao: Optional[date] = None
    turma_id: int
    questoes: List[QuestaoProvaCreate]
    numero_variacoes: int = 1  # Número de variações a criar (1 = sem variações)

    @field_validator('valor_total')
    @classmethod
    def validate_valor_total(cls, v):
        if v <= 0:
            raise ValueError('Valor total deve ser maior que 0')
        return v

    @field_validator('peso_multipla_escolha')
    @classmethod
    def validate_peso_me(cls, v):
        if v < 0 or v > 1:
            raise ValueError('Peso de múltipla escolha deve estar entre 0 e 1')
        return v

    @field_validator('peso_dissertativa')
    @classmethod
    def validate_peso_dis(cls, v):
        if v < 0 or v > 1:
            raise ValueError('Peso dissertativa deve estar entre 0 e 1')
        return v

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
    questao: dict  # QuestaoResponse simplificado

    class Config:
        from_attributes = True

class ProvaResponse(BaseModel):
    id: int
    valor_total: float
    peso_multipla_escolha: float
    peso_dissertativa: float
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
    valor_total: Optional[float] = None
    peso_multipla_escolha: Optional[float] = None
    peso_dissertativa: Optional[float] = None
    data_aplicacao: Optional[date] = None

    @field_validator('valor_total')
    @classmethod
    def validate_valor_total(cls, v):
        if v is not None and v <= 0:
            raise ValueError('Valor total deve ser maior que 0')
        return v

    @field_validator('peso_multipla_escolha')
    @classmethod
    def validate_peso_me(cls, v):
        if v is not None and (v < 0 or v > 1):
            raise ValueError('Peso de múltipla escolha deve estar entre 0 e 1')
        return v

    @field_validator('peso_dissertativa')
    @classmethod
    def validate_peso_dis(cls, v):
        if v is not None and (v < 0 or v > 1):
            raise ValueError('Peso dissertativa deve estar entre 0 e 1')
        return v