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

    # Definir usuários a serem criados
    users_data = [
        # Professores
        {
            "nome": "Maria Silva",
            "email": "maria.silva@donaduzzi.com",
            "senha": "senha123",
            "tipo_usuario": TipoUsuarioEnum.professor
        },
        {
            "nome": "João Santos",
            "email": "joao.santos@donaduzzi.com",
            "senha": "senha123",
            "tipo_usuario": TipoUsuarioEnum.professor
        },
        {
            "nome": "Ana Costa",
            "email": "ana.costa@donaduzzi.com",
            "senha": "senha123",
            "tipo_usuario": TipoUsuarioEnum.professor
        },
        # Coordenadores
        {
            "nome": "Carlos Souza",
            "email": "carlos.souza@donaduzzi.com",
            "senha": "senha123",
            "tipo_usuario": TipoUsuarioEnum.coordenador
        },
        {
            "nome": "Paula Lima",
            "email": "paula.lima@donaduzzi.com",
            "senha": "senha123",
            "tipo_usuario": TipoUsuarioEnum.coordenador
        }
    ]

    created_count = 0
    existing_count = 0

    for user_data in users_data:
        # Verificar se já existe
        result = await db.execute(
            select(Usuario).where(Usuario.email == user_data["email"])
        )
        existing_user = result.scalar_one_or_none()

        if existing_user:
            print(f"  Usuario '{user_data['email']}' ja existe.")
            existing_count += 1
            continue

        # Criar novo usuário
        new_user = Usuario(
            nome=user_data["nome"],
            email=user_data["email"],
            senha=get_password_hash(user_data["senha"]),
            tipo_usuario=user_data["tipo_usuario"],
            ativo=True
        )

        db.add(new_user)
        await db.commit()
        await db.refresh(new_user)

        print(f"  Criado: {user_data['nome']} ({user_data['email']}) - {user_data['tipo_usuario'].value}")
        created_count += 1

    print(f"\nResumo: {created_count} criados, {existing_count} ja existiam.")
    if created_count > 0:
        print("\nCredenciais de acesso:")
        print("  Senha padrao para todos: senha123")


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