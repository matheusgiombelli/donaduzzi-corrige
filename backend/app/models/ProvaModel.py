from app.database import Base
from sqlalchemy import Column, Integer, Numeric, Date, CheckConstraint, text, String
from sqlalchemy.orm import relationship
import uuid

class Prova(Base):
    __tablename__ = 'provas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    valor_total = Column(Numeric(4, 2), nullable=False, default=10.00, server_default=text("10.00"))
    peso_multipla_escolha = Column(Numeric(3, 2), nullable=False, default=0.40, server_default=text("0.40"))
    peso_dissertativa = Column(Numeric(3, 2), nullable=False, default=0.60, server_default=text("0.60"))
    data_aplicacao = Column(Date)

    # Campos para variações de prova
    grupo_prova_id = Column(String(36), nullable=True)  # UUID para agrupar variações
    variacao_numero = Column(Integer, nullable=False, default=1, server_default=text("1"))  # V1, V2, V3...

    # Relationships
    questoes_prova = relationship("QuestoesProva", back_populates="prova", cascade="all, delete-orphan")
    provas_turma = relationship("ProvaTurma", back_populates="prova", cascade="all, delete-orphan")
    respostas = relationship("Resposta", back_populates="prova")
    alternativas_prova = relationship("AlternativasProva", back_populates="prova", cascade="all, delete-orphan")

    __table_args__ = (
        CheckConstraint("ABS(peso_multipla_escolha + peso_dissertativa - 1.000) < 0.001", name="check_soma_pesos"),
        CheckConstraint("peso_multipla_escolha >= 0 AND peso_multipla_escolha <= 1", name="check_peso_me_valido"),
        CheckConstraint("peso_dissertativa >= 0 AND peso_dissertativa <= 1", name="check_peso_dis_valido"),
    )