"""
Script de inicializacao de questoes no banco de dados.
Cria questoes de multipla escolha e dissertativas para cada disciplina.

Uso:
    python scripts/init_questoes.py

Ou pelo Docker:
    docker-compose exec fastapi python scripts/init_questoes.py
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
from app.models.QuestaoModel import Questao, TipoQuestaoEnum, NivelPesoEnum
from app.models.AlternativaModel import Alternativa
from app.models.QuestaoAlternativasModel import QuestaoAlternativas


async def create_alternativas_for_questao(db: AsyncSession, questao: Questao, questao_index: int):
    """
    Cria 5 alternativas genericas para uma questao de multipla escolha.
    A alternativa correta e sempre a primeira (ordem 1).
    """
    alternativas_textos = [
        f"Alternativa correta para a questao {questao.titulo[:30]}...",
        f"Alternativa incorreta A para {questao.titulo[:30]}...",
        f"Alternativa incorreta B para {questao.titulo[:30]}...",
        f"Alternativa incorreta C para {questao.titulo[:30]}...",
        f"Alternativa incorreta D para {questao.titulo[:30]}..."
    ]

    for ordem, texto in enumerate(alternativas_textos, start=1):
        # Criar alternativa
        alternativa = Alternativa(texto=texto)
        db.add(alternativa)
        await db.flush()

        # Criar ligacao
        questao_alternativa = QuestaoAlternativas(
            questao_id=questao.id,
            alternativa_id=alternativa.id,
            ordem=ordem,
            correta=(ordem == 1)  # Primeira alternativa e sempre a correta
        )
        db.add(questao_alternativa)

    await db.commit()


# Banco de questoes por disciplina
QUESTOES_POR_DISCIPLINA = {
    "Desenvolvimento para Dispositivos Moveis": [
        {
            "titulo": "Ciclo de vida de aplicacoes moveis",
            "enunciado": "Qual metodo do ciclo de vida de uma Activity no Android e chamado quando a activity se torna visivel para o usuario?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Flutter Widgets",
            "enunciado": "No Flutter, qual e a diferenca principal entre StatelessWidget e StatefulWidget? Explique quando usar cada um.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Gerenciamento de estado",
            "enunciado": "Qual dessas opcoes NAO e uma solucao de gerenciamento de estado no Flutter?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "React Native - Components",
            "enunciado": "No React Native, qual componente e usado para criar listas longas e performaticas?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Async programming em mobile",
            "enunciado": "Explique o conceito de programacao assincrona no desenvolvimento mobile e cite pelo menos dois casos de uso praticos.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "Navegacao entre telas",
            "enunciado": "Qual pattern de navegacao permite empilhar telas e voltar para a tela anterior?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        }
    ],
    "Banco de Dados": [
        {
            "titulo": "Normalizacao de dados",
            "enunciado": "Uma tabela que possui dependencias transitivas esta em qual forma normal?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Transacoes ACID",
            "enunciado": "Explique cada uma das propriedades ACID em sistemas de gerenciamento de banco de dados.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "SQL Joins",
            "enunciado": "Qual tipo de JOIN retorna todos os registros quando ha correspondencia em qualquer uma das tabelas?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Indices em banco de dados",
            "enunciado": "Para que servem indices em banco de dados? Cite vantagens e desvantagens de seu uso.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Chaves primarias",
            "enunciado": "Qual restricao uma chave primaria (PRIMARY KEY) impoe sobre uma coluna?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Subconsultas SQL",
            "enunciado": "Qual palavra-chave SQL e usada para verificar se um valor existe em uma subconsulta?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        }
    ],
    "Persistencia em Banco de Dados": [
        {
            "titulo": "ORM - Object Relational Mapping",
            "enunciado": "O que e um ORM e quais sao suas principais vantagens no desenvolvimento de software?",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Hibernate - Mapeamento",
            "enunciado": "No Hibernate, qual anotacao e usada para mapear uma classe Java a uma tabela do banco de dados?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "JPA - EntityManager",
            "enunciado": "Qual metodo do EntityManager e usado para sincronizar o contexto de persistencia com o banco de dados?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Lazy vs Eager Loading",
            "enunciado": "Explique a diferenca entre Lazy Loading e Eager Loading em ORMs, e quando usar cada estrategia.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "SQLAlchemy - Session",
            "enunciado": "No SQLAlchemy, qual metodo e usado para adicionar um objeto ao contexto da sessao?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Cache de segundo nivel",
            "enunciado": "Qual e o proposito do cache de segundo nivel em frameworks ORM?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.alto
        }
    ],
    "Programacao Orientada a Objetos": [
        {
            "titulo": "Pilares da OOP",
            "enunciado": "Quais sao os quatro pilares fundamentais da Programacao Orientada a Objetos? Explique cada um brevemente.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Polimorfismo",
            "enunciado": "Qual conceito de POO permite que um objeto seja tratado como uma instancia de sua classe pai?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Encapsulamento",
            "enunciado": "Qual modificador de acesso em Java torna um atributo acessivel apenas dentro da propria classe?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Heranca vs Composicao",
            "enunciado": "Compare heranca e composicao em POO. Quando e mais apropriado usar composicao ao inves de heranca?",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "Classes abstratas",
            "enunciado": "Qual das alternativas descreve corretamente uma classe abstrata?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Interfaces",
            "enunciado": "Em Java 8+, qual recurso permite que interfaces tenham implementacao de metodos?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        }
    ],
    "Arquitetura de Software": [
        {
            "titulo": "Padrao MVC",
            "enunciado": "No padrao MVC (Model-View-Controller), qual camada e responsavel pela logica de apresentacao?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Microservicos vs Monolito",
            "enunciado": "Compare arquitetura monolitica com microservicos. Cite vantagens e desvantagens de cada abordagem.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "Design Patterns - Singleton",
            "enunciado": "Qual e o proposito do padrao de projeto Singleton?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Clean Architecture",
            "enunciado": "Explique os principios da Clean Architecture propostos por Robert C. Martin (Uncle Bob).",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "API REST",
            "enunciado": "Qual metodo HTTP e idempotente e usado para atualizar completamente um recurso?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "SOLID - SRP",
            "enunciado": "O que significa o principio SRP (Single Responsibility Principle) do SOLID?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        }
    ],
    "Testes de Software": [
        {
            "titulo": "Piramide de testes",
            "enunciado": "Na piramide de testes, qual tipo de teste deve estar em maior quantidade?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "TDD - Test Driven Development",
            "enunciado": "Explique o ciclo Red-Green-Refactor do TDD e suas vantagens no desenvolvimento de software.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Testes unitarios",
            "enunciado": "Qual das seguintes caracteristicas NAO e propria de um bom teste unitario?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        },
        {
            "titulo": "Mocks e Stubs",
            "enunciado": "Qual a diferenca entre Mock e Stub em testes de software? De exemplos de quando usar cada um.",
            "tipo": TipoQuestaoEnum.dissertativa,
            "nivel": NivelPesoEnum.alto
        },
        {
            "titulo": "Cobertura de testes",
            "enunciado": "O que significa ter 100% de cobertura de codigo em testes?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.baixo
        },
        {
            "titulo": "Testes de integracao",
            "enunciado": "Qual e o principal objetivo dos testes de integracao?",
            "tipo": TipoQuestaoEnum.multipla_escolha,
            "nivel": NivelPesoEnum.medio
        }
    ]
}


async def create_initial_questoes(db: AsyncSession):
    """Cria questoes iniciais se nao existirem"""

    # Buscar todas as disciplinas
    result = await db.execute(select(Disciplina).where(Disciplina.ativo == True))
    disciplinas = result.scalars().all()

    if not disciplinas:
        print("AVISO: Nenhuma disciplina encontrada. Execute init_disciplinas.py primeiro.")
        return

    created_count = 0
    existing_count = 0

    for disciplina in disciplinas:
        questoes_data = QUESTOES_POR_DISCIPLINA.get(disciplina.nome, [])

        if not questoes_data:
            print(f"  Nenhuma questao definida para '{disciplina.nome}'")
            continue

        print(f"\nProcessando disciplina: {disciplina.nome}")

        for questao_data in questoes_data:
            # Verificar se ja existe
            result = await db.execute(
                select(Questao).where(
                    Questao.titulo == questao_data["titulo"],
                    Questao.disciplina_id == disciplina.id
                )
            )
            existing_questao = result.scalar_one_or_none()

            if existing_questao:
                print(f"  Questao '{questao_data['titulo']}' ja existe.")
                existing_count += 1
                continue

            # Criar nova questao
            new_questao = Questao(
                titulo=questao_data["titulo"],
                enunciado=questao_data["enunciado"],
                disciplina_id=disciplina.id,
                tipo_questao=questao_data["tipo"],
                nivel_peso=questao_data["nivel"],
                numero_linhas=5 if questao_data["tipo"] == TipoQuestaoEnum.dissertativa else None
            )

            db.add(new_questao)
            await db.commit()
            await db.refresh(new_questao)

            # Criar alternativas se for multipla escolha
            if questao_data["tipo"] == TipoQuestaoEnum.multipla_escolha:
                await create_alternativas_for_questao(db, new_questao, created_count)

            tipo_str = "Multipla Escolha" if questao_data["tipo"] == TipoQuestaoEnum.multipla_escolha else "Dissertativa"
            print(f"  Criado: {questao_data['titulo']} ({tipo_str} - {questao_data['nivel'].value})")
            created_count += 1

    print(f"\nResumo: {created_count} questoes criadas, {existing_count} ja existiam.")


async def init_database():
    """Funcao principal de inicializacao"""
    print("Inicializando questoes no banco de dados...")
    print("-" * 50)

    async with async_session() as db:
        try:
            await create_initial_questoes(db)
            print("-" * 50)
            print("Inicializacao concluida com sucesso!")
        except Exception as e:
            print(f"Erro durante a inicializacao: {e}")
            await db.rollback()
            raise


if __name__ == "__main__":
    asyncio.run(init_database())
