import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'criar_questao_page.dart';
import 'questoes_estatisticas_page.dart';

/// Tela para visualizar questões de uma disciplina específica.
class VisualizarQuestoesDisciplinaPage extends ConsumerWidget {
  final Disciplina disciplina;

  const VisualizarQuestoesDisciplinaPage({
    super.key,
    required this.disciplina,
  });

  void _showQuestaoDetail(BuildContext context, dynamic questao) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (modalContext) => AppPageScaffold(
        title: questao.titulo,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Enunciado',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: CupertinoTheme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              questao.enunciado,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _DetailCard(
                    label: 'Tipo',
                    value: questao.tipoLabel,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DetailCard(
                    label: 'Peso',
                    value: questao.pesoLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final questoesAsync = ref.watch(questoesDaDisciplinaProvider);

    return AppPageScaffold(
      title: disciplina.nome,
      child: questoesAsync.when(
        loading: () => const Center(
          child: CupertinoActivityIndicator(),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Erro ao carregar questões',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.muted,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 16),
                CupertinoButton(
                  onPressed: () => ref.refresh(questoesDaDisciplinaProvider),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
        data: (questoes) => RefreshableScrollView(
          onRefresh: () async {
            ref.invalidate(questoesDaDisciplinaProvider);
            await ref.read(questoesDaDisciplinaProvider.future);
          },
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Header com botão de criar questão
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'Banco de Questões',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                      ),
                      // Botão de estatísticas
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        minSize: 0,
                        onPressed: () {
                          Navigator.of(context).push<void>(
                            CupertinoPageRoute<void>(
                              builder: (_) => QuestoesEstatisticasPage(
                                disciplinaId: disciplina.id,
                                disciplinaNome: disciplina.nome,
                              ),
                            ),
                          );
                        },
                        child: Icon(
                          PhosphorIconsRegular.chartBar,
                          color: colors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Botão "+ Nova"
                      CupertinoButton(
                        padding: const EdgeInsets.all(6),
                        minSize: 0,
                        onPressed: () async {
                          final result =
                              await Navigator.of(context).push<bool>(
                            CupertinoPageRoute<bool>(
                              builder: (_) => CriarQuestaoPage(
                                disciplina: disciplina,
                              ),
                            ),
                          );

                          if (result == true && context.mounted) {
                            ref.invalidate(questoesDaDisciplinaProvider);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                PhosphorIconsRegular.plus,
                                color: CupertinoColors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Nova',
                                style: TextStyle(
                                  color: CupertinoColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (questoes.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.border.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        'Nenhuma questão cadastrada.\nCrie sua primeira questão acima.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    ...questoes.map(
                      (questao) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _QuestaoListItem(
                          questao: questao,
                          onTap: () => _showQuestaoDetail(context, questao),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget personalizado para listar questão (simplificado).
class _QuestaoListItem extends ConsumerWidget {
  final dynamic questao; // Questao model
  final VoidCallback onTap;

  const _QuestaoListItem({
    required this.questao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.border.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              questao.titulo,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              questao.enunciado,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    questao.tipoLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.muted.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    questao.pesoLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de detalhe para exibir informações da questão.
class _DetailCard extends StatelessWidget {
  final String label;
  final String value;

  const _DetailCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: CupertinoColors.systemGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
