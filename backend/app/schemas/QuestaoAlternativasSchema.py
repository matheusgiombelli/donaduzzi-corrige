from pydantic import BaseModel
from typing import Optional

class QuestaoAlternativasCreate(BaseModel):
    questao_id: int
    alternativa_id: Optional[int] = None
    correta: bool = False

class QuestaoAlternativasResponse(BaseModel):
    id: int
    questao_id: int
    alternativa_id: Optional[int] = None
    correta: bool

    class Config:
        from_attributes = True

class QuestaoAlternativasUpdate(BaseModel):
    questao_id: Optional[int] = None
    alternativa_id: Optional[int] = None
    correta: Optional[bool] = None