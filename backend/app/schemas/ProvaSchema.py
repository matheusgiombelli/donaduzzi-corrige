from pydantic import BaseModel
from typing import Optional
from datetime import date

class ProvaCreate(BaseModel):
    valor_total: float
    peso_multipla_escolha: float
    peso_dissertativa: float
    data_aplicacao: Optional[date] = None

class ProvaResponse(BaseModel):
    id: int
    valor_total: float
    peso_multipla_escolha: float
    peso_dissertativa: float
    data_aplicacao: Optional[date] = None

    class Config:
        from_attributes = True

class ProvaUpdate(BaseModel):
    valor_total: Optional[float] = None
    peso_multipla_escolha: Optional[float] = None
    peso_dissertativa: Optional[float] = None
    data_aplicacao: Optional[date] = None