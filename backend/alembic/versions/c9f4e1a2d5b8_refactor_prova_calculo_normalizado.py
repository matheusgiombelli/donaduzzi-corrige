"""refactor prova calculo normalizado

Revision ID: c9f4e1a2d5b8
Revises: a5f8c2d91b3e
Create Date: 2025-12-02 10:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'c9f4e1a2d5b8'
down_revision: Union[str, None] = 'a5f8c2d91b3e'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. Remover constraints de validação de pesos da tabela provas
    op.drop_constraint('check_soma_pesos', 'provas', type_='check')
    op.drop_constraint('check_peso_me_valido', 'provas', type_='check')
    op.drop_constraint('check_peso_dis_valido', 'provas', type_='check')

    # 2. Remover colunas de peso da tabela provas
    op.drop_column('provas', 'valor_total')
    op.drop_column('provas', 'peso_multipla_escolha')
    op.drop_column('provas', 'peso_dissertativa')

    # 3. Adicionar coluna valor_bruto à tabela questoes_prova (nullable temporariamente)
    op.add_column('questoes_prova', sa.Column('valor_bruto', sa.Numeric(precision=5, scale=2), nullable=True))

    # 4. Calcular valores brutos para registros existentes
    # Este bloco SQL calcula o valor_bruto baseado no tipo e nível da questão
    op.execute("""
        UPDATE questoes_prova qp
        SET valor_bruto = (
            CASE
                -- Dissertativa
                WHEN q.tipo_questao = 'dissertativa' THEN
                    CASE
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'alto' THEN 1.4
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'medio' THEN 1.0
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'baixo' THEN 0.8
                        ELSE 1.0
                    END
                -- Múltipla Escolha
                WHEN q.tipo_questao = 'multipla_escolha' THEN
                    CASE
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'alto' THEN 0.7
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'medio' THEN 0.5
                        WHEN COALESCE(qp.nivel_peso_personalizado, q.nivel_peso) = 'baixo' THEN 0.4
                        ELSE 0.5
                    END
                ELSE 1.0
            END
        )
        FROM questao q
        WHERE qp.questao_id = q.id
    """)

    # 5. Tornar coluna valor_bruto NOT NULL após preenchimento
    op.alter_column('questoes_prova', 'valor_bruto', nullable=False)


def downgrade() -> None:
    # 1. Remover coluna valor_bruto
    op.drop_column('questoes_prova', 'valor_bruto')

    # 2. Adicionar colunas de peso de volta à tabela provas
    op.add_column('provas', sa.Column('valor_total', sa.Numeric(precision=4, scale=2), nullable=False, server_default='10.00'))
    op.add_column('provas', sa.Column('peso_multipla_escolha', sa.Numeric(precision=3, scale=2), nullable=False, server_default='0.40'))
    op.add_column('provas', sa.Column('peso_dissertativa', sa.Numeric(precision=3, scale=2), nullable=False, server_default='0.60'))

    # 3. Adicionar constraints de validação de volta
    op.create_check_constraint(
        'check_soma_pesos',
        'provas',
        'ABS(peso_multipla_escolha + peso_dissertativa - 1.000) < 0.001'
    )
    op.create_check_constraint(
        'check_peso_me_valido',
        'provas',
        'peso_multipla_escolha >= 0 AND peso_multipla_escolha <= 1'
    )
    op.create_check_constraint(
        'check_peso_dis_valido',
        'provas',
        'peso_dissertativa >= 0 AND peso_dissertativa <= 1'
    )
