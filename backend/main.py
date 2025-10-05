from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
import uvicorn

from app.database import init_db, close_db
from app.middleware import AuthMiddleware
from app.routers import api_router

@asynccontextmanager
async def lifespan(app: FastAPI):
    print("Iniciando aplicação...")
    try:
        await init_db()
        print("Conexão com banco de dados bem sucedida")
    except Exception as e:
        print(f"Erro ao conectar com banco: {e}")
        raise

    yield

    print("Encerrando aplicação...")
    try:
        await close_db()
        print("Conexões do banco fechadas")
    except Exception as e:
        print(f"Erro ao fechar conexões: {e}")

# Criar instância do FastAPI
app = FastAPI(
    title="Donaduzzi Corrige",
    description="",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    lifespan=lifespan
)

# Middleware CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure adequadamente em produção
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Middleware Autenticação
app.add_middleware(AuthMiddleware)

# Incluir routers
app.include_router(api_router)

def main():
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,     # Remover em produção
        workers=1,       # Para desenvolvimento; aumentar em produção
        log_level="info"
    )

if __name__ == "__main__":
    main()