from app.database import Base
from sqlalchemy import Column, Integer, String, Boolean, ForeignKey, text

class Disciplina(Base):
    __tablename__ = 'disciplinas'

    id = Column(Integer, primary_key=True, autoincrement=True)
    nome = Column(String(100), nullable=False)
    usuario_id = Column(Integer, ForeignKey('usuarios.id'), nullable=False)
    ativo = Column(Boolean, default=True, server_default=text("true"))