from app.database import Base
from sqlalchemy import Column, Integer, ForeignKey, UniqueConstraint

class ProvaTurma(Base):
    __tablename__ = 'provas_turma'

    id = Column(Integer, primary_key=True, autoincrement=True)
    prova_id = Column(Integer, ForeignKey('provas.id', ondelete="CASCADE"), nullable=False)
    turma_id = Column(Integer, ForeignKey('turmas.id', ondelete="CASCADE"), nullable=False)

    __table_args__ = (
        UniqueConstraint('prova_id', 'turma_id', name='unique_prova_turma'),
    )