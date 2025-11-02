from app.database import Base
from sqlalchemy import Column, Integer, Text, Boolean, SmallInteger, ForeignKey, CheckConstraint, UniqueConstraint
from sqlalchemy.orm import relationship


class QuestaoAlternativas(Base):
    __tablename__ = 'questao_alternativas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    questao_id = Column(Integer, ForeignKey('questao.id', ondelete='CASCADE'), nullable=False)
    texto = Column(Text, nullable=False)
    correta = Column(Boolean, default=False, server_default='0', nullable=False)
    ordem = Column(SmallInteger, nullable=False)

    questao = relationship("Questao", back_populates="alternativas")

    __table_args__ = (
        UniqueConstraint('questao_id', 'ordem', name='uq_questao_alternativas_ordem'),
        CheckConstraint('ordem >= 1 AND ordem <= 5', name='ck_questao_alternativas_ordem'),
    )
