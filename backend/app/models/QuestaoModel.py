from app.database import Base
import enum
from sqlalchemy import Column, Integer, Text, String, Enum, ForeignKey, text
from sqlalchemy.orm import relationship

class TipoQuestaoEnum(enum.Enum):
    multipla_escolha = "multipla_escolha"
    dissertativa = "dissertativa"

class NivelPesoEnum(enum.Enum):
    baixo = "baixo"
    medio = "medio"
    alto = "alto"

class Questao(Base):
    __tablename__ = 'questao'

    id = Column(Integer, primary_key=True, autoincrement=True)
    titulo = Column(Text, nullable=False)
    enunciado = Column(Text, nullable=False)
    imagem_url = Column(String(500))
    disciplina_id = Column(Integer, ForeignKey('disciplinas.id', ondelete='CASCADE'), nullable=False)
    numero_linhas = Column(Integer, nullable=True)

    tipo_questao = Column(
        Enum(TipoQuestaoEnum),
        nullable=False,
        default=TipoQuestaoEnum.multipla_escolha,
        server_default=text("'multipla_escolha'")
    )

    nivel_peso = Column(
        Enum(NivelPesoEnum),
        nullable=False,
        default=NivelPesoEnum.baixo,
        server_default=text("'baixo'")
    )

    # Relationships
    disciplina = relationship("Disciplina", back_populates="questoes")
    questao_alternativas = relationship("QuestaoAlternativas", back_populates="questao", cascade="all, delete-orphan")
    questoes_prova = relationship("QuestoesProva", back_populates="questao")