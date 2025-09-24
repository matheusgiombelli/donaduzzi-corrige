from dotenv import load_dotenv
import os
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, create_async_engine, async_sessionmaker
from sqlalchemy.orm import declarative_base
from typing import Annotated
from fastapi import Depends

# Usa as variáveis do .env
load_dotenv()
USER = os.getenv("DB_USER")
PASSWORD = os.getenv("DB_PASSWORD")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT")
DB_NAME = os.getenv("DB_NAME")

async def init_db():
    """Verifica conexão com banco de dados"""
    try:
        async with engine.begin() as conn:
            # await conn.run_sync(Base.metadata.create_all)
            await conn.execute(text("SELECT 1"))
        print("Conexão com banco de dados estabelecida com sucesso")
    except Exception as e:
        print(f"Erro ao inicializar banco: {e}")
        raise

async def get_db():
    """Injeção de dependência para sessões do banco"""
    async with async_session() as session:
        try:
            yield session
        except Exception as e:
            await session.rollback()
            print(f"Erro na sessão do banco: {e}")
            raise
        finally:
            await session.close()

async def close_db():
    """Fecha as conexões do banco de dados"""
    global engine
    if engine:
        await engine.dispose()
        print("Conexões do banco de dados fechadas")

DATABASE_URL = f"postgresql+asyncpg://{USER}:{PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"

engine = create_async_engine(
    DATABASE_URL, 
    echo=True,
    pool_size=5,
    max_overflow=10
)

async_session = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)

Base = declarative_base()

db_dependency = Annotated[AsyncSession, Depends(get_db)]