"""fix schema compliance with entities sql

Revision ID: b8e6de0121e2
Revises: 3bc3d9a81c37
Create Date: 2025-11-23 20:36:35.021072

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'b8e6de0121e2'
down_revision: Union[str, Sequence[str], None] = '3bc3d9a81c37'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    # 1. Dropar tabela questao_alternativas (nao faz parte do entities.sql)
    op.execute('DROP TABLE IF EXISTS questao_alternativas CASCADE')

    # 2. Adicionar numero_linhas se nao existir
    op.execute("""
        DO $$
        BEGIN
            IF NOT EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_name='questao' AND column_name='numero_linhas'
            ) THEN
                ALTER TABLE questao ADD COLUMN numero_linhas INTEGER;
            END IF;
        END $$;
    """)

    # 3. Corrigir FK de questao.disciplina_id (adicionar ON DELETE CASCADE)
    op.drop_constraint('questao_disciplina_id_fkey', 'questao', type_='foreignkey')
    op.create_foreign_key(
        'questao_disciplina_id_fkey',
        'questao', 'disciplinas',
        ['disciplina_id'], ['id'],
        ondelete='CASCADE'
    )

    # 4. Corrigir FK de questoes_prova.questao_id (CASCADE -> RESTRICT)
    op.drop_constraint('questoes_prova_questao_id_fkey', 'questoes_prova', type_='foreignkey')
    op.create_foreign_key(
        'questoes_prova_questao_id_fkey',
        'questoes_prova', 'questao',
        ['questao_id'], ['id'],
        ondelete='RESTRICT'
    )


def downgrade() -> None:
    """Downgrade schema."""
    # Reverter FK de questoes_prova.questao_id
    op.drop_constraint('questoes_prova_questao_id_fkey', 'questoes_prova', type_='foreignkey')
    op.create_foreign_key(
        'questoes_prova_questao_id_fkey',
        'questoes_prova', 'questao',
        ['questao_id'], ['id'],
        ondelete='CASCADE'
    )

    # Reverter FK de questao.disciplina_id
    op.drop_constraint('questao_disciplina_id_fkey', 'questao', type_='foreignkey')
    op.create_foreign_key(
        'questao_disciplina_id_fkey',
        'questao', 'disciplinas',
        ['disciplina_id'], ['id']
    )

    # Remover numero_linhas
    op.execute("""
        DO $$
        BEGIN
            IF EXISTS (
                SELECT 1 FROM information_schema.columns
                WHERE table_name='questao' AND column_name='numero_linhas'
            ) THEN
                ALTER TABLE questao DROP COLUMN numero_linhas;
            END IF;
        END $$;
    """)
