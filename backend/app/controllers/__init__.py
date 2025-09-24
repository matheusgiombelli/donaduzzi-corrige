from sqlalchemy.orm import declarative_base

Base = declarative_base()

# Importa suas models aqui para registrar no metadata
from .usuario import Usuario
