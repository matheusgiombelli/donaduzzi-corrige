"""
Constantes e funções para cálculo de notas de provas.

Este módulo define os pesos base e multiplicadores fixos para o cálculo
de valores brutos das questões e normalização de notas para 10 pontos.
"""

from app.models.QuestaoModel import TipoQuestaoEnum, NivelPesoEnum


# Pesos base por tipo de questão (FIXOS)
PESO_BASE = {
    TipoQuestaoEnum.dissertativa: 1.0,
    TipoQuestaoEnum.multipla_escolha: 0.5
}

# Multiplicadores por nível de dificuldade (FIXOS)
MULTIPLICADORES = {
    NivelPesoEnum.baixo: 0.8,
    NivelPesoEnum.medio: 1.0,
    NivelPesoEnum.alto: 1.4
}

# Valor máximo da prova (FIXO)
VALOR_TOTAL_PROVA = 10.0


def calcular_valor_bruto_questao(tipo_questao: TipoQuestaoEnum, nivel_peso: NivelPesoEnum) -> float:
    """
    Calcula o valor bruto de uma questão baseado no tipo e nível de dificuldade.

    Fórmula: valor_bruto = peso_base × multiplicador_nivel

    Args:
        tipo_questao: Tipo da questão (dissertativa ou múltipla escolha)
        nivel_peso: Nível de dificuldade (baixo, médio ou alto)

    Returns:
        Valor bruto da questão (float)

    Examples:
        >>> calcular_valor_bruto_questao(TipoQuestaoEnum.dissertativa, NivelPesoEnum.alto)
        1.4
        >>> calcular_valor_bruto_questao(TipoQuestaoEnum.multipla_escolha, NivelPesoEnum.baixo)
        0.4
    """
    peso_base = PESO_BASE[tipo_questao]
    multiplicador = MULTIPLICADORES[nivel_peso]
    return peso_base * multiplicador
