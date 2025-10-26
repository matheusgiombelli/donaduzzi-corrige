from pydantic import BaseModel
from typing import Optional
from enum import Enum

class TipoQuestaoEnum(str, Enum):
    multipla_escolha = "multipla_escolha"
    dissertativa = "dissertativa"

class NivelPesoEnum(str, Enum):
    baixo = "baixo"
    medio = "medio"
    alto = "alto"

class QuestaoCreate(BaseModel):
    titulo: str
    enunciado: str
    imagem_url: Optional[str] = None
    disciplina_id: int
    tipo_questao: TipoQuestaoEnum = TipoQuestaoEnum.multipla_escolha
    nivel_peso: NivelPesoEnum = NivelPesoEnum.baixo

class QuestaoResponse(BaseModel):
    id: int
    titulo: str
    enunciado: str
    imagem_url: Optional[str] = None
    disciplina_id: int
    tipo_questao: TipoQuestaoEnum
    nivel_peso: NivelPesoEnum

    class Config:
        from_attributes = True

class QuestaoUpdate(BaseModel):
    titulo: Optional[str] = None
    enunciado: Optional[str] = None
    imagem_url: Optional[str] = None
    tipo_questao: Optional[TipoQuestaoEnum] = None
    nivel_peso: Optional[NivelPesoEnum] = None