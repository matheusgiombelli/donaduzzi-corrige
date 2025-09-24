from app.database import Base
from sqlalchemy import Column, Integer, Text

class Alternativa(Base):
    __tablename__ = 'alternativa'

    id = Column(Integer, primary_key=True, autoincrement=True)
    texto = Column(Text, nullable=False)