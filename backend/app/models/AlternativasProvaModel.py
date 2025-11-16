from app.database import Base
from sqlalchemy import Column, Integer, SmallInteger, ForeignKey, UniqueConstraint, CheckConstraint
from sqlalchemy.orm import relationship


class AlternativasProva(Base):
    """
    Junction table para armazenar a ordem embaralhada de alternativas específicas de cada prova.

    Permite que cada variação de prova tenha suas próprias alternativas embaralhadas,
    mantendo a referência de qual alternativa é a correta (definida em alternativas_questao).
    """
    __tablename__ = 'alternativas_prova'

    id = Column(Integer, primary_key=True, autoincrement=True)
    prova_id = Column(Integer, ForeignKey('provas.id', ondelete="CASCADE"), nullable=False)
    questao_id = Column(Integer, ForeignKey('questao.id', ondelete="CASCADE"), nullable=False)
    alternativa_id = Column(Integer, ForeignKey('alternativa.id', ondelete="CASCADE"), nullable=False)
    ordem_embaralhada = Column(SmallInteger, nullable=False)

    # Relationships
    prova = relationship("Prova", back_populates="alternativas_prova")
    questao = relationship("Questao")
    alternativa = relationship("Alternativa")

    __table_args__ = (
        UniqueConstraint('prova_id', 'questao_id', 'alternativa_id', name='unique_prova_questao_alternativa'),
        UniqueConstraint('prova_id', 'questao_id', 'ordem_embaralhada', name='unique_prova_questao_ordem'),
        CheckConstraint('ordem_embaralhada >= 1 AND ordem_embaralhada <= 5', name='check_ordem_embaralhada_range'),
    )
