from pydantic import BaseModel
from typing import Optional
from enum import Enum

class NivelPesoEnum(str, Enum):
    baixo = "baixo"
    medio = "medio"
    alto = "alto"

class QuestoesProvaCreate(BaseModel):
    prova_id: int
    questao_id: int
    ordem_questao: int
    nivel_peso_personalizado: Optional[NivelPesoEnum] = None

class QuestoesProvaResponse(BaseModel):
    id: int
    prova_id: int
    questao_id: int
    ordem_questao: int
    nivel_peso_personalizado: Optional[NivelPesoEnum] = None

    class Config:
        from_attributes = True

class QuestoesProvaUpdate(BaseModel):
    prova_id: Optional[int] = None
    questao_id: Optional[int] = None
    ordem_questao: Optional[int] = None
    nivel_peso_personalizado: Optional[NivelPesoEnum] = None