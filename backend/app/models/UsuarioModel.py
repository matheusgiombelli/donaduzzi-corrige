from app.database import Base
import enum
from sqlalchemy import Column, Integer, String, Enum, text, Boolean
from sqlalchemy.orm import relationship

class TipoUsuarioEnum(enum.Enum):
    professor = "professor"
    coordenador = "coordenador"

class Usuario(Base):
    __tablename__ = 'usuarios'

    id = Column(Integer, primary_key=True, autoincrement=True)
    nome = Column(String(100), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    senha = Column(String(60), nullable=False)
    tipo_usuario = Column(Enum(TipoUsuarioEnum), nullable=False, default=TipoUsuarioEnum.professor, server_default=text("'professor'"))
    ativo = Column(Boolean, default=True)

    # Relationships
    disciplinas = relationship("Disciplina", back_populates="usuario")