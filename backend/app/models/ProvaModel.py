from app.database import Base
from sqlalchemy import Column, Integer, Numeric, Date, CheckConstraint, text, String, ForeignKey
from sqlalchemy.orm import relationship
import uuid

class Prova(Base):
    __tablename__ = 'provas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    data_aplicacao = Column(Date)
    professor_id = Column(Integer, ForeignKey('usuarios.id'), nullable=False)  # Professor criador

    # Campos para variações de prova
    grupo_prova_id = Column(String(36), nullable=True)  # UUID para agrupar variações
    variacao_numero = Column(Integer, nullable=False, default=1, server_default=text("1"))  # V1, V2, V3...

    # Relationships
    professor = relationship("Usuario", backref="provas")
    questoes_prova = relationship("QuestoesProva", back_populates="prova", cascade="all, delete-orphan")
    provas_turma = relationship("ProvaTurma", back_populates="prova", cascade="all, delete-orphan")
    respostas = relationship("Resposta", back_populates="prova")
    alternativas_prova = relationship("AlternativasProva", back_populates="prova", cascade="all, delete-orphan")

