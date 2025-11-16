"""add alternativas_prova table

Revision ID: a5f8c2d91b3e
Revises: 1828cdfd488d
Create Date: 2025-11-30 23:50:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'a5f8c2d91b3e'
down_revision: Union[str, None] = '1828cdfd488d'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    # Create alternativas_prova table
    op.create_table(
        'alternativas_prova',
        sa.Column('id', sa.Integer(), nullable=False, autoincrement=True),
        sa.Column('prova_id', sa.Integer(), nullable=False),
        sa.Column('questao_id', sa.Integer(), nullable=False),
        sa.Column('alternativa_id', sa.Integer(), nullable=False),
        sa.Column('ordem_embaralhada', sa.SmallInteger(), nullable=False),
        sa.ForeignKeyConstraint(['prova_id'], ['provas.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['questao_id'], ['questao.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['alternativa_id'], ['alternativa.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
        sa.UniqueConstraint('prova_id', 'questao_id', 'alternativa_id', name='unique_prova_questao_alternativa'),
        sa.UniqueConstraint('prova_id', 'questao_id', 'ordem_embaralhada', name='unique_prova_questao_ordem'),
        sa.CheckConstraint('ordem_embaralhada >= 1 AND ordem_embaralhada <= 5', name='check_ordem_embaralhada_range'),
    )


def downgrade() -> None:
    """Downgrade schema."""
    # Drop alternativas_prova table
    op.drop_table('alternativas_prova')
