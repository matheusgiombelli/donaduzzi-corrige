"""
Script de inicializacao de turmas no banco de dados.
Cria turmas para cada disciplina de Engenharia de Software.

Uso:
    python scripts/init_turmas.py

Ou pelo Docker:
    docker-compose exec fastapi python scripts/init_turmas.py
"""

import asyncio
import sys
import os

# Adicionar o diretorio raiz ao path para imports funcionarem
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import async_session
from app.models.TurmaModel import Turma
from app.models.DisciplinaModel import Disciplina


async def create_initial_turmas(db: AsyncSession):
    """Cria turmas iniciais se nao existirem"""

    # Buscar todas as disciplinas
    result = await db.execute(select(Disciplina).where(Disciplina.ativo == True))
    disciplinas = result.scalars().all()

    if not disciplinas:
        print("AVISO: Nenhuma disciplina encontrada. Execute init_disciplinas.py primeiro.")
        return

    print(f"Encontradas {len(disciplinas)} disciplinas ativas.\n")

    created_count = 0
    existing_count = 0

    # Para cada disciplina, criar turmas A e B
    for disciplina in disciplinas:
        turmas_config = [
            {"nome": "A", "semestre": 1},
            {"nome": "B", "semestre": 1}
        ]

        for turma_config in turmas_config:
            turma_nome = f"{turma_config['nome']}"

            # Verificar se ja existe
            result = await db.execute(
                select(Turma).where(
                    Turma.nome == turma_nome,
                    Turma.disciplina_id == disciplina.id,
                    Turma.ano == 2025,
                    Turma.semestre == turma_config["semestre"]
                )
            )
            existing_turma = result.scalar_one_or_none()

            if existing_turma:
                print(f"  Turma '{turma_nome}' da disciplina '{disciplina.nome}' ja existe.")
                existing_count += 1
                continue

            # Criar nova turma
            new_turma = Turma(
                nome=turma_nome,
                ano=2025,
                semestre=turma_config["semestre"],
                disciplina_id=disciplina.id,
                ativo=True
            )

            db.add(new_turma)
            await db.commit()
            await db.refresh(new_turma)

            print(f"  Criado: Turma {turma_nome} - {disciplina.nome} (2025/{turma_config['semestre']})")
            created_count += 1

    print(f"\nResumo: {created_count} turmas criadas, {existing_count} ja existiam.")


async def init_database():
    """Funcao principal de inicializacao"""
    print("Inicializando turmas no banco de dados...")
    print("-" * 50)

    async with async_session() as db:
        try:
            await create_initial_turmas(db)
            print("-" * 50)
            print("Inicializacao concluida com sucesso!")
        except Exception as e:
            print(f"Erro durante a inicializacao: {e}")
            await db.rollback()
            raise


if __name__ == "__main__":
    asyncio.run(init_database())
