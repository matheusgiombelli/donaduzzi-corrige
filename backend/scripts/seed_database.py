"""
Script principal de inicializacao do banco de dados.
Executa todos os scripts de seed na ordem correta.

Este script:
1. Cria usuarios (professores e coordenadores)
2. Cria disciplinas vinculadas aos professores
3. Cria turmas para cada disciplina
4. Cria questoes para cada disciplina

Uso:
    python scripts/seed_database.py

Ou pelo Docker:
    docker-compose exec fastapi python scripts/seed_database.py
"""

import asyncio
import sys
import os
from datetime import datetime

# Adicionar o diretorio raiz ao path para imports funcionarem
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import async_session
from app.models.UsuarioModel import Usuario, TipoUsuarioEnum
from app.models.DisciplinaModel import Disciplina
from app.models.TurmaModel import Turma
from app.models.QuestaoModel import Questao
from app.login import get_password_hash

# Importar funcoes de outros scripts
from init_users import create_initial_users
from init_disciplinas import create_initial_disciplinas
from init_turmas import create_initial_turmas
from init_questoes import create_initial_questoes


async def get_database_stats(db: AsyncSession):
    """Retorna estatisticas do banco de dados"""
    stats = {}

    # Contar usuarios
    result = await db.execute(select(Usuario))
    stats['usuarios'] = len(result.scalars().all())

    # Contar disciplinas
    result = await db.execute(select(Disciplina))
    stats['disciplinas'] = len(result.scalars().all())

    # Contar turmas
    result = await db.execute(select(Turma))
    stats['turmas'] = len(result.scalars().all())

    # Contar questoes
    result = await db.execute(select(Questao))
    stats['questoes'] = len(result.scalars().all())

    return stats


async def seed_database():
    """Funcao principal que executa todos os seeds"""
    print("=" * 70)
    print(" SEED DATABASE - Donaduzzi Corrige")
    print("=" * 70)
    print(f" Iniciado em: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 70)

    async with async_session() as db:
        try:
            # Estatisticas antes
            print("\n[INFO] Verificando estado atual do banco de dados...")
            stats_before = await get_database_stats(db)
            print(f"  Usuarios: {stats_before['usuarios']}")
            print(f"  Disciplinas: {stats_before['disciplinas']}")
            print(f"  Turmas: {stats_before['turmas']}")
            print(f"  Questoes: {stats_before['questoes']}")

            # Executar seeds na ordem
            print("\n" + "=" * 70)
            print("[1/4] CRIANDO USUARIOS...")
            print("=" * 70)
            await create_initial_users(db)

            print("\n" + "=" * 70)
            print("[2/4] CRIANDO DISCIPLINAS...")
            print("=" * 70)
            await create_initial_disciplinas(db)

            print("\n" + "=" * 70)
            print("[3/4] CRIANDO TURMAS...")
            print("=" * 70)
            await create_initial_turmas(db)

            print("\n" + "=" * 70)
            print("[4/4] CRIANDO QUESTOES...")
            print("=" * 70)
            await create_initial_questoes(db)

            # Estatisticas depois
            print("\n" + "=" * 70)
            print("[INFO] Estado final do banco de dados:")
            print("=" * 70)
            stats_after = await get_database_stats(db)
            print(f"  Usuarios: {stats_after['usuarios']} (+{stats_after['usuarios'] - stats_before['usuarios']})")
            print(f"  Disciplinas: {stats_after['disciplinas']} (+{stats_after['disciplinas'] - stats_before['disciplinas']})")
            print(f"  Turmas: {stats_after['turmas']} (+{stats_after['turmas'] - stats_before['turmas']})")
            print(f"  Questoes: {stats_after['questoes']} (+{stats_after['questoes'] - stats_before['questoes']})")

            print("\n" + "=" * 70)
            print(" SEED CONCLUIDO COM SUCESSO!")
            print("=" * 70)
            print("\nContas de teste disponiveis:")
            print("-" * 70)
            print("  PROFESSORES:")
            print("    - maria.silva@donaduzzi.com (senha: senha123)")
            print("    - joao.santos@donaduzzi.com (senha: senha123)")
            print("    - ana.costa@donaduzzi.com (senha: senha123)")
            print("\n  COORDENADORES:")
            print("    - carlos.souza@donaduzzi.com (senha: senha123)")
            print("    - paula.lima@donaduzzi.com (senha: senha123)")
            print("=" * 70)

        except Exception as e:
            print("\n" + "=" * 70)
            print(" ERRO DURANTE O SEED!")
            print("=" * 70)
            print(f"Erro: {e}")
            print("\nRevertendo alteracoes...")
            await db.rollback()
            raise


if __name__ == "__main__":
    try:
        asyncio.run(seed_database())
    except KeyboardInterrupt:
        print("\n\nSeed interrompido pelo usuario.")
        sys.exit(1)
    except Exception as e:
        print(f"\nFalha ao executar seed: {e}")
        sys.exit(1)
