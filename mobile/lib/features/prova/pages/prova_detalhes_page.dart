import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Página de detalhes completos de uma prova.
///
/// Mostra todas as informações da prova incluindo questões completas com alternativas.
class ProvaDetalhesPage extends ConsumerWidget {
  final int provaId;

  const ProvaDetalhesPage({
    required this.provaId,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final provaAsync = ref.watch(provaPorIdProvider(provaId));

    return AppPageScaffold(
      title: 'Detalhes da Prova',
      child: provaAsync.when(
        loading: () => const Center(
          child: CupertinoActivityIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIconsRegular.warningCircle,
                size: 64,
                color: colors.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Erro ao carregar prova',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colors.error,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CupertinoButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Voltar',
                  style: TextStyle(color: colors.primary),
                ),
              ),
            ],
          ),
        ),
        data: (prova) => _buildContent(context, ref, prova),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Prova prova) {
    final colors = ref.colors;
    final dataFormatada = '${prova.dataAplicacao.day.toString().padLeft(2, '0')}/'
        '${prova.dataAplicacao.month.toString().padLeft(2, '0')}/'
        '${prova.dataAplicacao.year}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Card de informações gerais
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    PhosphorIconsFill.fileText,
                    color: colors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${prova.disciplinaNome} - ${prova.turmaNome}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                        if (prova.temVariacoes) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${prova.variacaoLabel} de ${prova.totalVariacoes}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 1,
                color: colors.border,
              ),
              const SizedBox(height: 16),
              _InfoRow(
                icon: PhosphorIconsRegular.calendar,
                label: 'Data de Aplicação',
                value: dataFormatada,
                colors: colors,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: PhosphorIconsRegular.chartBar,
                label: 'Valor Total',
                value: '10.00 pontos (normalizado)',
                colors: colors,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: PhosphorIconsRegular.listBullets,
                label: 'Total de Questões',
                value: '${prova.questoes.length}',
                colors: colors,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Cálculo Normalizado
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
          ),
          child: ref.watch(calculoProvaProvider(prova.id)).when(
            loading: () => const Center(child: CupertinoActivityIndicator()),
            error: (error, stack) => Text(
              'Erro ao carregar cálculo',
              style: TextStyle(color: colors.error, fontSize: 13),
            ),
            data: (calculo) => Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Bruto Possível:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      calculo.totalBrutoPossivel.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Fator de Normalização:',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.text.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      '${calculo.fatorNormalizacao.toStringAsFixed(4)}x',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.text.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 1,
                  color: colors.border.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nota Máxima:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      '10.00 pontos',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Header de questões
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Questões',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${prova.questoes.length}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Lista de questões
        ...prova.questoes.asMap().entries.map((entry) {
          final questaoProva = entry.value;
          final questao = questaoProva.questao;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _QuestaoCard(
              questao: questao,
              ordem: questaoProva.ordem,
              valorBruto: questaoProva.valorBruto,
              colors: colors,
            ),
          );
        }).toList(),
      ],
    );
  }
}

/// Linha de informação com ícone, label e valor.
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final dynamic colors;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: colors.muted,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: colors.muted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
      ],
    );
  }
}

/// Card individual de questão com detalhes completos.
class _QuestaoCard extends StatelessWidget {
  final Questao questao;
  final int ordem;
  final double valorBruto;
  final dynamic colors;

  const _QuestaoCard({
    required this.questao,
    required this.ordem,
    required this.valorBruto,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header com número e tipo
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '$ordem',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      questao.titulo,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${questao.tipoLabel} • ${questao.pesoLabel}',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.muted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${valorBruto.toStringAsFixed(2)} pts',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            height: 1,
            color: colors.border,
          ),
          const SizedBox(height: 12),

          // Enunciado
          Text(
            'Enunciado:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            questao.enunciado,
            style: TextStyle(
              fontSize: 14,
              color: colors.text,
              height: 1.4,
            ),
          ),

          // Alternativas (se múltipla escolha)
          if (questao.tipoQuestao == TipoQuestao.multiplaEscolha &&
              questao.alternativas.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Alternativas:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 8),
            ...questao.alternativas.map((alternativa) {
              final letra = String.fromCharCode(64 + alternativa.ordem);
              final isCorreta = alternativa.correta;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isCorreta
                        ? CupertinoColors.systemGreen.withOpacity(0.1)
                        : colors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCorreta
                          ? CupertinoColors.systemGreen
                          : colors.border,
                      width: isCorreta ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isCorreta
                              ? CupertinoColors.systemGreen
                              : colors.border.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            letra,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isCorreta
                                  ? CupertinoColors.white
                                  : colors.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          alternativa.texto,
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.text,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (isCorreta) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          CupertinoIcons.checkmark_circle_fill,
                          color: CupertinoColors.systemGreen,
                          size: 18,
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ],

          // Número de linhas (se dissertativa)
          if (questao.tipoQuestao == TipoQuestao.dissertativa &&
              questao.numeroLinhas != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    PhosphorIconsRegular.textAlignLeft,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Espaço para resposta: ${questao.numeroLinhas} linhas',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
