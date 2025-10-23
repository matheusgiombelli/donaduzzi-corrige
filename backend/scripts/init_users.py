"""
Script de inicialização de dados do banco de dados.
Cria usuários padrão para testes e desenvolvimento.

Uso:
    python scripts/init_users.py

Ou pelo Docker:
    docker-compose exec fastapi python scripts/init_users.py
"""

import asyncio
import sys
import os

# Adicionar o diretório raiz ao path para imports funcionarem
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import async_session
from app.models.UsuarioModel import Usuario, TipoUsuarioEnum
from app.login import get_password_hash

async def create_initial_users(db: AsyncSession):
    """Cria usuários iniciais se não existirem"""

    # Usuário professor padrão
    professor_email = "professor@donaduzzi.com"

    # Verificar se já existe
    result = await db.execute(select(Usuario).where(Usuario.email == professor_email))
    existing_user = result.scalar_one_or_none()

    if existing_user:
        print(f"Usuário '{professor_email}' já existe no banco de dados.")
        return

    # Criar novo usuário
    professor = Usuario(
        nome="Professor Teste",
        email=professor_email,
        senha=get_password_hash("professor123"),
        tipo_usuario=TipoUsuarioEnum.professor,
        ativo=True
    )

    db.add(professor)
    await db.commit()
    await db.refresh(professor)

    print(f"Usuário professor criado com sucesso!")
    print(f"  Email: {professor_email}")
    print(f"  Senha: professor123")
    print(f"  Tipo: {professor.tipo_usuario.value}")


async def init_database():
    """Função principal de inicialização"""
    print("Inicializando dados do banco de dados...")
    print("-" * 50)

    async with async_session() as db:
        try:
            await create_initial_users(db)
            print("-" * 50)
            print("Inicialização concluída com sucesso!")
        except Exception as e:
            print(f"Erro durante a inicialização: {e}")
            await db.rollback()
            raise


if __name__ == "__main__":
    asyncio.run(init_database())