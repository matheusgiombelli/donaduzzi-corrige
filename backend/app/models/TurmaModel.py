from app.database import Base
from sqlalchemy import Column, Integer, String, ForeignKey, Boolean, text, CheckConstraint

class Turma(Base):
    __tablename__ = 'turmas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    nome = Column(String(20), nullable=False)
    ano = Column(Integer, nullable=False, server_default=text("EXTRACT(YEAR FROM CURRENT_DATE)::INT"))
    semestre = Column(Integer, default=1, server_default=text("1"))
    disciplina_id = Column(Integer, ForeignKey('disciplinas.id', ondelete='CASCADE'), nullable=False)
    ativo = Column(Boolean, default=True, server_default=text("true"))

    __table_args__ = (
        CheckConstraint("semestre IN (1, 2)", name="check_semestre_valido"),
    )