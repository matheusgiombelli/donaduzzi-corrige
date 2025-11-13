from app.database import Base
from sqlalchemy import Column, Integer, String, ForeignKey, Boolean, Numeric, UniqueConstraint, CheckConstraint, text
from sqlalchemy.orm import relationship

class Resposta(Base):
    __tablename__ = 'respostas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    matricula_aluno = Column(String(8))
    prova_id = Column(Integer, ForeignKey('provas.id'), nullable=False)
    questoes_prova_id = Column(Integer, ForeignKey('questoes_prova.id', ondelete="RESTRICT"), nullable=False)
    alternativa_escolhida_id = Column(Integer, ForeignKey('alternativa.id', ondelete="SET NULL"), nullable=True)
    nota_questao = Column(Numeric(4, 2), default=0, server_default=text("0"))
    acertou = Column(Boolean, default=False, server_default=text("false"))

    # Relationships
    prova = relationship("Prova", back_populates="respostas")
    questoes_prova = relationship("QuestoesProva", back_populates="respostas")
    alternativa_escolhida = relationship("Alternativa")

    __table_args__ = (
        UniqueConstraint('matricula_aluno', 'questoes_prova_id', name='unique_resposta_aluno_questao'),
        CheckConstraint("nota_questao >= 0", name="check_nota_positiva"),
    )