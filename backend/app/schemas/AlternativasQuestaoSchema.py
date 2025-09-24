from pydantic import BaseModel
from typing import Optional

class AlternativasQuestaoCreate(BaseModel):
    questao_id: int
    alternativa_id: Optional[int] = None
    correta: bool = False

class AlternativasQuestaoResponse(BaseModel):
    id: int
    questao_id: int
    alternativa_id: Optional[int] = None
    correta: bool

    class Config:
        from_attributes = True

class AlternativasQuestaoUpdate(BaseModel):
    questao_id: Optional[int] = None
    alternativa_id: Optional[int] = None
    correta: Optional[bool] = None