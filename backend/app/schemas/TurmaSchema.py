from pydantic import BaseModel, Field
from typing import Optional

class TurmaCreate(BaseModel):
    nome: str = Field(..., max_length=20)
    ano: int
    semestre: Optional[int] = Field(default=1, ge=1, le=2)
    disciplina_id: int
    ativo: Optional[bool] = True

class TurmaResponse(BaseModel):
    id: int
    nome: str
    ano: int
    semestre: int
    disciplina_id: int
    ativo: bool

    class Config:
        from_attributes = True

class TurmaUpdate(BaseModel):
    nome: Optional[str] = Field(None, max_length=20)
    ano: Optional[int] = None
    semestre: Optional[int] = Field(None, ge=1, le=2)
    disciplina_id: Optional[int] = None
    ativo: Optional[bool] = None