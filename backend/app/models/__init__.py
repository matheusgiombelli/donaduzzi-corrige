from app.database import Base

from app.models.UsuarioModel import Usuario, TipoUsuarioEnum
from app.models.TurmaModel import Turma
from app.models.DisciplinaModel import Disciplina
from app.models.ProvaModel import Prova
from app.models.QuestaoModel import Questao, TipoQuestaoEnum, NivelPesoEnum
from app.models.AlternativaModel import Alternativa
from app.models.RespostaModel import Resposta
from app.models.QuestaoAlternativasModel import QuestaoAlternativas
from app.models.QuestoesProvaModel import QuestoesProva
from app.models.ProvasTurmaModel import ProvaTurma
from app.models.AlternativasProvaModel import AlternativasProva

__all__ = [
    'Base',
    'Usuario',
    'TipoUsuarioEnum',
    'Turma',
    'Disciplina',
    'Prova',
    'Questao',
    'TipoQuestaoEnum',
    'NivelPesoEnum',
    'Alternativa',
    'Resposta',
    'QuestaoAlternativas',
    'QuestoesProva',
    'ProvaTurma',
    'AlternativasProva',
]
