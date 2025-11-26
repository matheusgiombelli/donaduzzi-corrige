"""add professor_id to provas

Revision ID: d0b200b42f1a
Revises: c9f4e1a2d5b8
Create Date: 2025-12-03 04:21:40.695889

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'd0b200b42f1a'
down_revision: Union[str, Sequence[str], None] = 'c9f4e1a2d5b8'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    # 1. Adicionar coluna professor_id (nullable temporariamente)
    op.add_column('provas', sa.Column('professor_id', sa.Integer(), nullable=True))

    # 2. Preencher registros existentes com o primeiro professor disponível
    # (ou null se não houver professores - para ambientes de teste)
    op.execute("""
        UPDATE provas
        SET professor_id = (
            SELECT id FROM usuarios WHERE tipo_usuario = 'professor' LIMIT 1
        )
        WHERE professor_id IS NULL
    """)

    # 3. Tornar coluna NOT NULL (após preenchimento)
    op.alter_column('provas', 'professor_id', nullable=False)

    # 4. Adicionar foreign key constraint
    op.create_foreign_key(
        'fk_provas_professor_id',
        'provas', 'usuarios',
        ['professor_id'], ['id']
    )


def downgrade() -> None:
    """Downgrade schema."""
    # Remover foreign key
    op.drop_constraint('fk_provas_professor_id', 'provas', type_='foreignkey')

    # Remover coluna
    op.drop_column('provas', 'professor_id')
