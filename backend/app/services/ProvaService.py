from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload
from typing import Optional
import random
import uuid

from app.models.ProvaModel import Prova
from app.models.TurmaModel import Turma
from app.models.QuestaoModel import Questao, TipoQuestaoEnum
from app.models.ProvasTurmaModel import ProvaTurma
from app.models.QuestoesProvaModel import QuestoesProva
from app.models.QuestaoAlternativasModel import QuestaoAlternativas
from app.models.AlternativasProvaModel import AlternativasProva
from app.schemas.ProvaSchema import ProvaCreate, ProvaUpdate


class ProvaService:
    def __init__(self, db: AsyncSession):
        self.db = db

    async def list_provas(
        self,
        professor_id: int,
        turma_id: Optional[int] = None,
        grupo_prova_id: Optional[str] = None,
        skip: int = 0,
        limit: int = 100
    ):
        """Lista provas com filtros opcionais.

        Se grupo_prova_id for fornecido, retorna todas as variações desse grupo.
        Caso contrário, retorna apenas a primeira variação de cada grupo de provas.
        Para provas sem variações (grupo_prova_id NULL), retorna normalmente.

        Provas são sempre filtradas por professor_id (isolamento de dados).
        """
        query = select(Prova).options(
            selectinload(Prova.questoes_prova),
            selectinload(Prova.provas_turma)
        )

        # CRÍTICO: Filtrar apenas provas do professor logado
        query = query.where(Prova.professor_id == professor_id)

        if turma_id:
            # Filtrar por turma através da junction table
            query = query.join(ProvaTurma).where(ProvaTurma.turma_id == turma_id)

        # Se grupo_prova_id fornecido, buscar TODAS as variações desse grupo
        if grupo_prova_id:
            query = query.where(Prova.grupo_prova_id == grupo_prova_id)
        else:
            # Filtrar para mostrar apenas variação 1 de cada grupo
            # Para provas sem variações (grupo_prova_id NULL), mostra todas
            query = query.where(
                (Prova.variacao_numero == 1) | (Prova.grupo_prova_id == None)
            )

        query = query.offset(skip).limit(limit)

        result = await self.db.execute(query)
        provas = result.scalars().all()

        # Enriquecer com dados de turma e disciplina
        provas_enriquecidas = []
        for prova in provas:
            prova_dict = await self._enrich_prova(prova)
            provas_enriquecidas.append(prova_dict)

        return provas_enriquecidas

    async def get_prova_by_id(self, prova_id: int, professor_id: int):
        """Busca uma prova específica por ID com dados enriquecidos.

        Provas são sempre filtradas por professor_id (isolamento de dados).
        """
        result = await self.db.execute(
            select(Prova)
            .options(
                selectinload(Prova.questoes_prova),
                selectinload(Prova.provas_turma)
            )
            .where(Prova.id == prova_id)
            .where(Prova.professor_id == professor_id)  # CRÍTICO: Isolamento
        )
        prova = result.scalar_one_or_none()

        if not prova:
            return None

        return await self._enrich_prova(prova)

    async def create_prova(self, data: ProvaCreate, professor_id: int):
        """Cria uma nova prova com questões e turma (com variações se solicitado)."""
        # Validar se a turma existe
        turma_result = await self.db.execute(
            select(Turma).where(Turma.id == data.turma_id)
        )
        turma = turma_result.scalar_one_or_none()

        if not turma:
            raise ValueError(f'Turma com ID {data.turma_id} não encontrada')

        # Validar se todas as questões existem
        questoes_ids = [q.questao_id for q in data.questoes]
        result = await self.db.execute(
            select(Questao)
            .options(selectinload(Questao.questao_alternativas))
            .where(Questao.id.in_(questoes_ids))
        )
        questoes_encontradas = result.scalars().all()

        if len(questoes_encontradas) != len(questoes_ids):
            raise ValueError('Uma ou mais questões não foram encontradas')

        # Se número de variações > 1, criar variações
        if data.numero_variacoes > 1:
            return await self._create_prova_variations(data, questoes_encontradas, professor_id)

        # Criar prova única (sem variações)
        prova = Prova(
            data_aplicacao=data.data_aplicacao,
            professor_id=professor_id,  # CRÍTICO: Associar ao professor
            grupo_prova_id=None,
            variacao_numero=1
        )

        self.db.add(prova)
        await self.db.flush()

        # Criar ligação com turma
        prova_turma = ProvaTurma(
            prova_id=prova.id,
            turma_id=data.turma_id
        )
        self.db.add(prova_turma)

        # Criar ligações com questões e calcular valores brutos
        from app.constants.calculo_prova import calcular_valor_bruto_questao

        for questao_data in data.questoes:
            # Buscar questão para obter tipo e nível
            questao = next(q for q in questoes_encontradas if q.id == questao_data.questao_id)

            # Determinar nível a usar (personalizado ou padrão da questão)
            nivel_usar = questao_data.nivel_peso_personalizado or questao.nivel_peso

            # Calcular valor bruto
            valor_bruto = calcular_valor_bruto_questao(questao.tipo_questao, nivel_usar)

            questao_prova = QuestoesProva(
                prova_id=prova.id,
                questao_id=questao_data.questao_id,
                ordem_questao=questao_data.ordem_questao,
                nivel_peso_personalizado=questao_data.nivel_peso_personalizado,
                valor_bruto=valor_bruto
            )
            self.db.add(questao_prova)

        await self.db.commit()
        await self.db.refresh(prova)

        return await self.get_prova_by_id(prova.id, professor_id)

    async def _create_prova_variations(self, data: ProvaCreate, questoes_encontradas, professor_id: int):
        """Cria N variações de uma prova com questões e alternativas embaralhadas."""
        from app.constants.calculo_prova import calcular_valor_bruto_questao

        grupo_id = str(uuid.uuid4())

        # Criar cada variação
        for variacao_num in range(1, data.numero_variacoes + 1):
            # Criar prova da variação
            prova = Prova(
                data_aplicacao=data.data_aplicacao,
                professor_id=professor_id,  # CRÍTICO: Associar ao professor
                grupo_prova_id=grupo_id,
                variacao_numero=variacao_num
            )

            self.db.add(prova)
            await self.db.flush()

            # Criar ligação com turma
            prova_turma = ProvaTurma(
                prova_id=prova.id,
                turma_id=data.turma_id
            )
            self.db.add(prova_turma)

            # Embaralhar ordem das questões
            questoes_shuffled = random.sample(data.questoes, len(data.questoes))

            # Criar ligações com questões (ordem embaralhada) e calcular valores brutos
            for nova_ordem, questao_data in enumerate(questoes_shuffled, start=1):
                # Buscar questão para obter tipo e nível
                questao = next(q for q in questoes_encontradas if q.id == questao_data.questao_id)

                # Determinar nível a usar (personalizado ou padrão da questão)
                nivel_usar = questao_data.nivel_peso_personalizado or questao.nivel_peso

                # Calcular valor bruto
                valor_bruto = calcular_valor_bruto_questao(questao.tipo_questao, nivel_usar)

                questao_prova = QuestoesProva(
                    prova_id=prova.id,
                    questao_id=questao_data.questao_id,
                    ordem_questao=nova_ordem,  # Nova ordem embaralhada
                    nivel_peso_personalizado=questao_data.nivel_peso_personalizado,
                    valor_bruto=valor_bruto
                )
                self.db.add(questao_prova)

                # Embaralhar alternativas para questões de múltipla escolha
                if questao.tipo_questao == TipoQuestaoEnum.multipla_escolha:
                    await self._shuffle_questao_alternatives(questao.id, prova.id)

        await self.db.commit()

        # Retornar a primeira variação enriquecida (como representante)
        result = await self.db.execute(
            select(Prova)
            .where(Prova.grupo_prova_id == grupo_id)
            .where(Prova.variacao_numero == 1)
        )
        primeira_prova = result.scalar_one()

        return await self.get_prova_by_id(primeira_prova.id, professor_id)

    async def _get_questao_alternatives(self, prova_id: int, questao_id: int):
        """
        Busca alternativas de uma questão para uma prova específica.

        Se existirem registros em alternativas_prova (prova com variações), usa a ordem
        embaralhada. Caso contrário, usa a ordem padrão de alternativas_questao.
        """
        from app.models.AlternativaModel import Alternativa

        # Tentar buscar alternativas embaralhadas desta prova
        result = await self.db.execute(
            select(AlternativasProva)
            .options(selectinload(AlternativasProva.alternativa))
            .where(AlternativasProva.prova_id == prova_id)
            .where(AlternativasProva.questao_id == questao_id)
            .order_by(AlternativasProva.ordem_embaralhada)
        )
        alternativas_prova = result.scalars().all()

        # Se houver alternativas embaralhadas, usar elas
        if alternativas_prova:
            # Buscar info de correta de alternativas_questao
            alternativas_list = []
            for alt_prova in alternativas_prova:
                # Buscar se é correta
                result_correta = await self.db.execute(
                    select(QuestaoAlternativas)
                    .where(QuestaoAlternativas.questao_id == questao_id)
                    .where(QuestaoAlternativas.alternativa_id == alt_prova.alternativa_id)
                )
                questao_alt = result_correta.scalar_one_or_none()

                alternativas_list.append({
                    'id': alt_prova.alternativa_id,
                    'questao_id': questao_id,
                    'texto': alt_prova.alternativa.texto,
                    'ordem': alt_prova.ordem_embaralhada,
                    'correta': questao_alt.correta if questao_alt else False
                })
            return alternativas_list

        # Caso contrário, usar ordem padrão de alternativas_questao
        result = await self.db.execute(
            select(QuestaoAlternativas)
            .options(selectinload(QuestaoAlternativas.alternativa))
            .where(QuestaoAlternativas.questao_id == questao_id)
            .order_by(QuestaoAlternativas.ordem)
        )
        alternativas_questao = result.scalars().all()

        return [{
            'id': alt.alternativa_id,
            'questao_id': questao_id,
            'texto': alt.alternativa.texto,
            'ordem': alt.ordem,
            'correta': alt.correta
        } for alt in alternativas_questao]

    async def _shuffle_questao_alternatives(self, questao_id: int, prova_id: int):
        """
        Embaralha a ordem das alternativas de uma questão para uma prova específica.

        Cria registros em alternativas_prova com ordem embaralhada, mantendo
        a referência de qual alternativa é a correta (definida em alternativas_questao).
        """
        # Buscar alternativas da questão
        result = await self.db.execute(
            select(QuestaoAlternativas)
            .where(QuestaoAlternativas.questao_id == questao_id)
            .order_by(QuestaoAlternativas.ordem)
        )
        alternativas = result.scalars().all()

        if len(alternativas) == 0:
            return

        # Criar lista de ordens embaralhadas (1, 2, 3, 4, 5)
        ordens_originais = list(range(1, len(alternativas) + 1))
        ordens_embaralhadas = random.sample(ordens_originais, len(ordens_originais))

        # Criar registros em alternativas_prova com ordem embaralhada
        for alt, ordem_embaralhada in zip(alternativas, ordens_embaralhadas):
            alternativa_prova = AlternativasProva(
                prova_id=prova_id,
                questao_id=questao_id,
                alternativa_id=alt.alternativa_id,
                ordem_embaralhada=ordem_embaralhada
            )
            self.db.add(alternativa_prova)

    async def update_prova(self, prova_id: int, data: ProvaUpdate, professor_id: int):
        """Atualiza uma prova existente (ou todas as variações se for grupo).

        Provas são sempre filtradas por professor_id (isolamento de dados).
        """
        result = await self.db.execute(
            select(Prova)
            .where(Prova.id == prova_id)
            .where(Prova.professor_id == professor_id)  # CRÍTICO: Isolamento
        )
        prova = result.scalar_one_or_none()

        if not prova:
            return None

        # Se tem grupo_prova_id, atualizar todas as variações
        if prova.grupo_prova_id:
            result = await self.db.execute(
                select(Prova)
                .where(Prova.grupo_prova_id == prova.grupo_prova_id)
                .where(Prova.professor_id == professor_id)  # CRÍTICO: Isolamento
            )
            todas_variacoes = result.scalars().all()

            for variacao in todas_variacoes:
                if data.data_aplicacao is not None:
                    variacao.data_aplicacao = data.data_aplicacao
        else:
            # Prova única, atualizar normalmente
            if data.data_aplicacao is not None:
                prova.data_aplicacao = data.data_aplicacao

        await self.db.commit()
        await self.db.refresh(prova)

        return await self.get_prova_by_id(prova.id, professor_id)

    async def delete_prova(self, prova_id: int, professor_id: int):
        """Deleta uma prova (ou todas as variações se for grupo).

        Provas são sempre filtradas por professor_id (isolamento de dados).
        """
        result = await self.db.execute(
            select(Prova)
            .where(Prova.id == prova_id)
            .where(Prova.professor_id == professor_id)  # CRÍTICO: Isolamento
        )
        prova = result.scalar_one_or_none()

        if not prova:
            return False

        # Se tem grupo_prova_id, deletar todas as variações
        if prova.grupo_prova_id:
            result = await self.db.execute(
                select(Prova).where(Prova.grupo_prova_id == prova.grupo_prova_id)
            )
            todas_variacoes = result.scalars().all()

            for variacao in todas_variacoes:
                await self.db.delete(variacao)
        else:
            await self.db.delete(prova)

        await self.db.commit()
        return True

    async def _enrich_prova(self, prova: Prova):
        """Enriquece uma prova com dados de turma e disciplina."""
        # Buscar dados da turma
        prova_turma = prova.provas_turma[0] if prova.provas_turma else None
        turma_nome = "—"
        disciplina_nome = "—"

        if prova_turma:
            # Buscar turma com disciplina
            result = await self.db.execute(
                select(Turma)
                .options(selectinload(Turma.disciplina))
                .where(Turma.id == prova_turma.turma_id)
            )
            turma = result.scalar_one_or_none()

            if turma:
                turma_nome = turma.nome
                if turma.disciplina:
                    disciplina_nome = turma.disciplina.nome

        # Buscar questões com dados completos
        questoes_enriquecidas = []
        for questao_prova in prova.questoes_prova:
            result = await self.db.execute(
                select(Questao)
                .options(selectinload(Questao.questao_alternativas))
                .where(Questao.id == questao_prova.questao_id)
            )
            questao = result.scalar_one_or_none()

            if questao:
                questao_dict = {
                    'id': questao_prova.id,
                    'questao_id': questao.id,
                    'ordem_questao': questao_prova.ordem_questao,
                    'nivel_peso_personalizado': questao_prova.nivel_peso_personalizado,
                    'valor_bruto': float(questao_prova.valor_bruto),
                    'questao': {
                        'id': questao.id,
                        'titulo': questao.titulo,
                        'enunciado': questao.enunciado,
                        'tipo_questao': questao.tipo_questao.value,
                        'nivel_peso': questao.nivel_peso.value,
                        'numero_linhas': questao.numero_linhas,
                        'disciplina_id': questao.disciplina_id,
                        'imagem_url': questao.imagem_url,
                    }
                }

                # Buscar alternativas para questões de múltipla escolha
                if questao.tipo_questao == TipoQuestaoEnum.multipla_escolha:
                    alternativas = await self._get_questao_alternatives(prova.id, questao.id)
                    questao_dict['questao']['alternativas'] = alternativas

                questoes_enriquecidas.append(questao_dict)

        # Ordenar questões por ordem
        questoes_enriquecidas.sort(key=lambda q: q['ordem_questao'])

        # Contar total de variações se pertence a um grupo
        total_variacoes = 1
        if prova.grupo_prova_id:
            result = await self.db.execute(
                select(Prova)
                .where(Prova.grupo_prova_id == prova.grupo_prova_id)
            )
            total_variacoes = len(result.scalars().all())

        return {
            'id': prova.id,
            'data_aplicacao': prova.data_aplicacao,
            'disciplina_nome': disciplina_nome,
            'turma_nome': turma_nome,
            'questoes': questoes_enriquecidas,
            'grupo_prova_id': prova.grupo_prova_id,
            'variacao_numero': prova.variacao_numero,
            'total_variacoes': total_variacoes
        }

    async def adicionar_questao_prova(
        self,
        prova_id: int,
        questao_id: int,
        ordem_questao: int,
        nivel_peso_personalizado: Optional[str] = None
    ):
        """
        Adiciona uma questão a uma prova existente.

        Se a prova possui variações (grupo_prova_id), adiciona a questão em todas as variações.

        Args:
            prova_id: ID da prova
            questao_id: ID da questão a adicionar
            ordem_questao: Ordem da questão na prova
            nivel_peso_personalizado: Nível de peso personalizado (opcional)

        Returns:
            QuestoesProva criado

        Raises:
            ValueError: Se prova ou questão não forem encontradas
        """
        from app.constants.calculo_prova import calcular_valor_bruto_questao
        from app.models.QuestaoModel import NivelPesoEnum

        # Validar se prova existe
        prova = await self.db.get(Prova, prova_id)
        if not prova:
            raise ValueError(f'Prova {prova_id} não encontrada')

        # Validar se questão existe
        questao = await self.db.get(Questao, questao_id)
        if not questao:
            raise ValueError(f'Questão {questao_id} não encontrada')

        # Determinar nível a usar
        if nivel_peso_personalizado:
            nivel_usar = NivelPesoEnum(nivel_peso_personalizado)
        else:
            nivel_usar = questao.nivel_peso

        # Calcular valor bruto
        valor_bruto = calcular_valor_bruto_questao(questao.tipo_questao, nivel_usar)

        # Criar associação para a prova principal
        questao_prova = QuestoesProva(
            prova_id=prova_id,
            questao_id=questao_id,
            ordem_questao=ordem_questao,
            nivel_peso_personalizado=nivel_peso_personalizado,
            valor_bruto=valor_bruto
        )
        self.db.add(questao_prova)

        # Se prova tem variações, adicionar em todas
        if prova.grupo_prova_id:
            result = await self.db.execute(
                select(Prova)
                .where(Prova.grupo_prova_id == prova.grupo_prova_id)
                .where(Prova.id != prova_id)  # Excluir prova atual
            )
            outras_variacoes = result.scalars().all()

            for variacao in outras_variacoes:
                qp_variacao = QuestoesProva(
                    prova_id=variacao.id,
                    questao_id=questao_id,
                    ordem_questao=ordem_questao,  # Mesma ordem
                    nivel_peso_personalizado=nivel_peso_personalizado,
                    valor_bruto=valor_bruto
                )
                self.db.add(qp_variacao)

        await self.db.commit()
        await self.db.refresh(questao_prova)
        return questao_prova

    async def remover_questao_prova(self, questao_prova_id: int) -> bool:
        """
        Remove uma questão de uma prova.

        Se a prova possui variações, remove a questão de todas as variações do grupo.

        Args:
            questao_prova_id: ID do registro QuestoesProva

        Returns:
            True se removeu com sucesso, False se não encontrou
        """
        # Buscar questao_prova
        questao_prova = await self.db.get(QuestoesProva, questao_prova_id)
        if not questao_prova:
            return False

        prova = await self.db.get(Prova, questao_prova.prova_id)

        # Se prova tem variações, remover de todas
        if prova and prova.grupo_prova_id:
            result = await self.db.execute(
                select(QuestoesProva)
                .where(QuestoesProva.prova_id.in_(
                    select(Prova.id).where(Prova.grupo_prova_id == prova.grupo_prova_id)
                ))
                .where(QuestoesProva.questao_id == questao_prova.questao_id)
            )
            questoes_prova_variacoes = result.scalars().all()

            for qp in questoes_prova_variacoes:
                await self.db.delete(qp)
        else:
            await self.db.delete(questao_prova)

        await self.db.commit()
        return True

    async def atualizar_questao_prova(
        self,
        questao_prova_id: int,
        ordem_questao: Optional[int] = None,
        nivel_peso_personalizado: Optional[str] = None
    ):
        """
        Atualiza ordem ou nível de uma questão na prova.

        Se o nível for alterado, recalcula o valor_bruto automaticamente.

        Args:
            questao_prova_id: ID do registro QuestoesProva
            ordem_questao: Nova ordem (opcional)
            nivel_peso_personalizado: Novo nível personalizado (opcional)

        Returns:
            QuestoesProva atualizado ou None se não encontrado
        """
        from app.constants.calculo_prova import calcular_valor_bruto_questao
        from app.models.QuestaoModel import NivelPesoEnum

        questao_prova = await self.db.get(QuestoesProva, questao_prova_id)
        if not questao_prova:
            return None

        # Atualizar ordem
        if ordem_questao is not None:
            questao_prova.ordem_questao = ordem_questao

        # Atualizar nível e recalcular valor bruto
        if nivel_peso_personalizado is not None:
            questao_prova.nivel_peso_personalizado = nivel_peso_personalizado

            # Recalcular valor bruto
            questao = await self.db.get(Questao, questao_prova.questao_id)
            if questao:
                nivel_usar = NivelPesoEnum(nivel_peso_personalizado) if nivel_peso_personalizado else questao.nivel_peso
                questao_prova.valor_bruto = calcular_valor_bruto_questao(questao.tipo_questao, nivel_usar)

        await self.db.commit()
        await self.db.refresh(questao_prova)
        return questao_prova

    async def recalcular_valores_brutos_prova(self, prova_id: int):
        """
        Recalcula valores brutos de todas as questões de uma prova.

        Útil para corrigir inconsistências ou após mudanças nas constantes de cálculo.

        Args:
            prova_id: ID da prova
        """
        from app.constants.calculo_prova import calcular_valor_bruto_questao

        result = await self.db.execute(
            select(QuestoesProva).where(QuestoesProva.prova_id == prova_id)
        )
        questoes_prova = result.scalars().all()

        for qp in questoes_prova:
            questao = await self.db.get(Questao, qp.questao_id)
            if questao:
                nivel_usar = qp.nivel_peso_personalizado or questao.nivel_peso
                qp.valor_bruto = calcular_valor_bruto_questao(questao.tipo_questao, nivel_usar)

        await self.db.commit()
