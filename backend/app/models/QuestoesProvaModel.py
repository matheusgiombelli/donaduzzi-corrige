from app.database import Base
import enum
from sqlalchemy import Column, Integer, ForeignKey, Enum, SmallInteger, UniqueConstraint, CheckConstraint

class NivelPesoEnum(enum.Enum):
    baixo = "baixo"
    medio = "medio"
    alto = "alto"

class QuestoesProva(Base):
    __tablename__ = 'questoes_prova'

    id = Column(Integer, primary_key=True, autoincrement=True)
    prova_id = Column(Integer, ForeignKey('provas.id', ondelete="CASCADE"), nullable=False)
    questao_id = Column(Integer, ForeignKey('questao.id', ondelete="CASCADE"), nullable=False)
    ordem_questao = Column(SmallInteger, nullable=False)
    nivel_peso_personalizado = Column(Enum(NivelPesoEnum), nullable=True)

    __table_args__ = (
        UniqueConstraint('prova_id', 'ordem_questao', name='unique_questao_ordem'),
        UniqueConstraint('prova_id', 'questao_id', name='unique_questao_prova'),
        CheckConstraint('ordem_questao > 0', name='check_ordem_positiva')
    )