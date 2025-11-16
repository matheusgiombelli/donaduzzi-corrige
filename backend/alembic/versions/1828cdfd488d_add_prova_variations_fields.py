"""add_prova_variations_fields

Revision ID: 1828cdfd488d
Revises: d20e97281807
Create Date: 2025-11-30 23:45:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '1828cdfd488d'
down_revision: Union[str, None] = 'd20e97281807'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Adicionar campos de variação à tabela provas
    op.add_column('provas', sa.Column('grupo_prova_id', sa.String(length=36), nullable=True))
    op.add_column('provas', sa.Column('variacao_numero', sa.Integer(), nullable=False, server_default='1'))


def downgrade() -> None:
    # Remover campos de variação
    op.drop_column('provas', 'variacao_numero')
    op.drop_column('provas', 'grupo_prova_id')
