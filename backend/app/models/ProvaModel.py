from app.database import Base
from sqlalchemy import Column, Integer, Numeric, Date, CheckConstraint, text
from sqlalchemy.orm import relationship

class Prova(Base):
    __tablename__ = 'provas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    valor_total = Column(Numeric(4, 2), nullable=False, default=10.00, server_default=text("10.00"))
    peso_multipla_escolha = Column(Numeric(3, 2), nullable=False, default=0.40, server_default=text("0.40"))
    peso_dissertativa = Column(Numeric(3, 2), nullable=False, default=0.60, server_default=text("0.60"))
    data_aplicacao = Column(Date)

    # Relationships
    questoes_prova = relationship("QuestoesProva", back_populates="prova", cascade="all, delete-orphan")
    provas_turma = relationship("ProvaTurma", back_populates="prova", cascade="all, delete-orphan")
    respostas = relationship("Resposta", back_populates="prova")

    __table_args__ = (
        CheckConstraint("ABS(peso_multipla_escolha + peso_dissertativa - 1.000) < 0.001", name="check_soma_pesos"),
        CheckConstraint("peso_multipla_escolha >= 0 AND peso_multipla_escolha <= 1", name="check_peso_me_valido"),
        CheckConstraint("peso_dissertativa >= 0 AND peso_dissertativa <= 1", name="check_peso_dis_valido"),
    )