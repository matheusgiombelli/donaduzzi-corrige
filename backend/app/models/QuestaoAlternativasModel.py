from app.database import Base
from sqlalchemy import Column, Integer, SmallInteger, ForeignKey, Boolean, UniqueConstraint, CheckConstraint
from sqlalchemy.orm import relationship

class QuestaoAlternativas(Base):
    __tablename__ = 'alternativas_questao'

    id = Column(Integer, primary_key=True, autoincrement=True)
    questao_id = Column(Integer, ForeignKey('questao.id', ondelete="CASCADE"), nullable=False)
    alternativa_id = Column(Integer, ForeignKey('alternativa.id', ondelete="CASCADE"), nullable=False)
    ordem = Column(SmallInteger, nullable=False)
    correta = Column(Boolean, default=False, server_default='false')

    # Relationships
    questao = relationship("Questao", back_populates="questao_alternativas")
    alternativa = relationship("Alternativa", back_populates="questao_alternativas")

    __table_args__ = (
        UniqueConstraint('questao_id', 'alternativa_id', name='unique_questao_alternativa'),
        UniqueConstraint('questao_id', 'ordem', name='unique_questao_alternativa_ordem'),
        CheckConstraint('ordem >= 1 AND ordem <= 5', name='check_alternativa_ordem_range'),
    )
