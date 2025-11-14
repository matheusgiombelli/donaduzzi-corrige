from pydantic import BaseModel, field_validator
from typing import Optional, List
from enum import Enum

class TipoQuestaoEnum(str, Enum):
    multipla_escolha = "multipla_escolha"
    dissertativa = "dissertativa"

class NivelPesoEnum(str, Enum):
    baixo = "baixo"
    medio = "medio"
    alto = "alto"

class AlternativaCreate(BaseModel):
    texto: str
    correta: bool = False
    ordem: int

class AlternativaResponse(BaseModel):
    id: int
    alternativa_id: int
    texto: str
    correta: bool
    ordem: int

    class Config:
        from_attributes = True

class QuestaoCreate(BaseModel):
    titulo: str
    enunciado: str
    imagem_url: Optional[str] = None
    disciplina_id: int
    tipo_questao: TipoQuestaoEnum = TipoQuestaoEnum.multipla_escolha
    nivel_peso: NivelPesoEnum = NivelPesoEnum.baixo
    numero_linhas: Optional[int] = None
    alternativas: Optional[List[AlternativaCreate]] = None

    @field_validator('alternativas')
    @classmethod
    def validate_alternativas(cls, v, info):
        tipo_questao = info.data.get('tipo_questao')
        if tipo_questao == TipoQuestaoEnum.multipla_escolha:
            if not v or len(v) != 5:
                raise ValueError('Questões de múltipla escolha devem ter exatamente 5 alternativas')
            if sum(1 for alt in v if alt.correta) != 1:
                raise ValueError('Deve haver exatamente 1 alternativa correta')
            ordens = [alt.ordem for alt in v]
            if sorted(ordens) != [1, 2, 3, 4, 5]:
                raise ValueError('Alternativas devem ter ordem de 1 a 5')
        elif tipo_questao == TipoQuestaoEnum.dissertativa:
            if v:
                raise ValueError('Questões dissertativas não devem ter alternativas')
        return v

    @field_validator('numero_linhas')
    @classmethod
    def validate_numero_linhas(cls, v, info):
        tipo_questao = info.data.get('tipo_questao')
        if tipo_questao == TipoQuestaoEnum.dissertativa:
            if v is None or v <= 0:
                raise ValueError('Questões dissertativas devem ter número de linhas maior que 0')
        return v

class QuestaoResponse(BaseModel):
    id: int
    titulo: str
    enunciado: str
    imagem_url: Optional[str] = None
    disciplina_id: int
    tipo_questao: TipoQuestaoEnum
    nivel_peso: NivelPesoEnum
    numero_linhas: Optional[int] = None
    alternativas: List[AlternativaResponse] = []

    class Config:
        from_attributes = True

class QuestaoUpdate(BaseModel):
    titulo: Optional[str] = None
    enunciado: Optional[str] = None
    imagem_url: Optional[str] = None
    tipo_questao: Optional[TipoQuestaoEnum] = None
    nivel_peso: Optional[NivelPesoEnum] = None
    numero_linhas: Optional[int] = None