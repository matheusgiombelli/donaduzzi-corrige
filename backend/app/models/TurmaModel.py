from app.database import Base
from sqlalchemy import Column, Integer, String, ForeignKey, Boolean, text, CheckConstraint
from sqlalchemy.orm import relationship

class Turma(Base):
    __tablename__ = 'turmas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    nome = Column(String(20), nullable=False)
    ano = Column(Integer, nullable=False, server_default=text("EXTRACT(YEAR FROM CURRENT_DATE)::INT"))
    semestre = Column(Integer, default=1, server_default=text("1"))
    disciplina_id = Column(Integer, ForeignKey('disciplinas.id', ondelete='CASCADE'), nullable=False)
    ativo = Column(Boolean, default=True, server_default=text("true"))

    # Relationships
    disciplina = relationship("Disciplina", back_populates="turmas")
    provas_turma = relationship("ProvaTurma", back_populates="turma", cascade="all, delete-orphan")

    __table_args__ = (
        CheckConstraint("semestre IN (1, 2)", name="check_semestre_valido"),
    )