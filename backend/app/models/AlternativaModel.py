from app.database import Base
from sqlalchemy import Column, Integer, Text
from sqlalchemy.orm import relationship

class Alternativa(Base):
    __tablename__ = 'alternativa'

    id = Column(Integer, primary_key=True, autoincrement=True)
    texto = Column(Text, nullable=False)

    # Relationships
    questao_alternativas = relationship("QuestaoAlternativas", back_populates="alternativa", cascade="all, delete-orphan")