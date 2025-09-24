from pydantic import BaseModel
from typing import Optional

class DisciplinaCreate(BaseModel):
    nome: str
    usuario_id: int
    ativo: Optional[bool] = True

class DisciplinaResponse(BaseModel):
    id: int
    nome: str
    usuario_id: int
    ativo: bool

    class Config:
        from_attributes = True

class DisciplinaUpdate(BaseModel):
    nome: Optional[str] = None
    usuario_id: Optional[int] = None
    ativo: Optional[bool] = None