from pydantic import BaseModel
from typing import Optional

class RespostaCreate(BaseModel):
    matricula_aluno: str
    prova_id: int
    questoes_prova_id: int
    alternativa_escolhida_id: Optional[int] = None
    nota_questao: float = 0.0
    acertou: bool = False

class RespostaResponse(BaseModel):
    id: int
    matricula_aluno: str
    prova_id: int
    questoes_prova_id: int
    alternativa_escolhida_id: Optional[int] = None
    nota_questao: float
    acertou: bool

    class Config:
        from_attributes = True

class RespostaUpdate(BaseModel):
    matricula_aluno: Optional[str] = None
    prova_id: Optional[int] = None
    questoes_prova_id: Optional[int] = None
    alternativa_escolhida_id: Optional[int] = None
    nota_questao: Optional[float] = None
    acertou: Optional[bool] = None