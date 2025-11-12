"""
Script de inicializacao de disciplinas no banco de dados.
Cria disciplinas de Engenharia de Software para testes e desenvolvimento.

Uso:
    python scripts/init_disciplinas.py

Ou pelo Docker:
    docker-compose exec fastapi python scripts/init_disciplinas.py
"""

import asyncio
import sys
import os

# Adicionar o diretorio raiz ao path para imports funcionarem
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import async_session
from app.models.DisciplinaModel import Disciplina
from app.models.UsuarioModel import Usuario


async def create_initial_disciplinas(db: AsyncSession):
    """Cria disciplinas iniciais se nao existirem"""

    # Buscar professores pelo email
    professores_emails = {
        "maria.silva@donaduzzi.com": "Maria Silva",
        "joao.santos@donaduzzi.com": "Joao Santos",
        "ana.costa@donaduzzi.com": "Ana Costa"
    }

    professores = {}
    for email, nome in professores_emails.items():
        result = await db.execute(select(Usuario).where(Usuario.email == email))
        professor = result.scalar_one_or_none()
        if professor:
            professores[nome] = professor
        else:
            print(f"AVISO: Professor '{email}' nao encontrado. Execute init_users.py primeiro.")
            return

    # Definir disciplinas a serem criadas
    disciplinas_data = [
        {
            "nome": "Desenvolvimento para Dispositivos Moveis",
            "professor": professores["Maria Silva"]
        },
        {
            "nome": "Banco de Dados",
            "professor": professores["Joao Santos"]
        },
        {
            "nome": "Persistencia em Banco de Dados",
            "professor": professores["Ana Costa"]
        },
        {
            "nome": "Programacao Orientada a Objetos",
            "professor": professores["Maria Silva"]
        },
        {
            "nome": "Arquitetura de Software",
            "professor": professores["Joao Santos"]
        },
        {
            "nome": "Testes de Software",
            "professor": professores["Ana Costa"]
        }
    ]

    created_count = 0
    existing_count = 0

    for disc_data in disciplinas_data:
        # Verificar se ja existe
        result = await db.execute(
            select(Disciplina).where(
                Disciplina.nome == disc_data["nome"],
                Disciplina.usuario_id == disc_data["professor"].id
            )
        )
        existing_disc = result.scalar_one_or_none()

        if existing_disc:
            print(f"  Disciplina '{disc_data['nome']}' ja existe.")
            existing_count += 1
            continue

        # Criar nova disciplina
        new_disciplina = Disciplina(
            nome=disc_data["nome"],
            usuario_id=disc_data["professor"].id,
            ativo=True
        )

        db.add(new_disciplina)
        await db.commit()
        await db.refresh(new_disciplina)

        print(f"  Criado: {disc_data['nome']} - Prof. {disc_data['professor'].nome}")
        created_count += 1

    print(f"\nResumo: {created_count} disciplinas criadas, {existing_count} ja existiam.")


async def init_database():
    """Funcao principal de inicializacao"""
    print("Inicializando disciplinas no banco de dados...")
    print("-" * 50)

    async with async_session() as db:
        try:
            await create_initial_disciplinas(db)
            print("-" * 50)
            print("Inicializacao concluida com sucesso!")
        except Exception as e:
            print(f"Erro durante a inicializacao: {e}")
            await db.rollback()
            raise


if __name__ == "__main__":
    asyncio.run(init_database())
