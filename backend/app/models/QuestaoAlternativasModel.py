from app.database import Base
from sqlalchemy import Column, Integer, ForeignKey, Boolean, UniqueConstraint, text

class QuestaoAlternativas(Base):
    __tablename__ = 'alternativas_questao'

    id = Column(Integer, primary_key=True, autoincrement=True)
    questao_id = Column(Integer, ForeignKey('questoes_prova.id', ondelete="CASCADE"), nullable=False)
    alternativa_id = Column(Integer, ForeignKey('alternativa.id'), nullable=True)
    correta = Column(Boolean, default=False, server_default='0')

    __table_args__ = (
        UniqueConstraint('questao_id', 'alternativa_id', name='unique_alternativa_ordem'),
    )
