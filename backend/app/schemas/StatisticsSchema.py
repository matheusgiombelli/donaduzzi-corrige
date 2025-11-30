from pydantic import BaseModel
from typing import List


class DisciplinaStatItem(BaseModel):
    """Item de estatística com nome da disciplina e contagem de provas."""
    disciplina_nome: str
    total_provas: int

    class Config:
        from_attributes = True


class ProvasPorDisciplinaResponse(BaseModel):
    """Resposta com estatísticas de provas por disciplina."""
    titulo: str
    items: List[DisciplinaStatItem]
    total_geral: int

    class Config:
        from_attributes = True
