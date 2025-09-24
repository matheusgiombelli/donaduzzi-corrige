from pydantic import BaseModel
from typing import Optional

class ProvaTurmaCreate(BaseModel):
    prova_id: int
    turma_id: int

class ProvaTurmaResponse(BaseModel):
    id: int
    prova_id: int
    turma_id: int

    class Config:
        from_attributes = True

class ProvaTurmaUpdate(BaseModel):
    prova_id: Optional[int] = None
    turma_id: Optional[int] = None