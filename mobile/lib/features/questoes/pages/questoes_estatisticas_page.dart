import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/app_page_scaffold.dart';
import 'package:donaduzzi_corrige/core/widgets/refreshable_scroll_view.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/widgets/questao_statistics_charts.dart';

/// Página de estatísticas de questões de uma disciplina.
///
/// Exibe 3 gráficos de barras:
/// 1. Questões por Tipo (Múltipla Escolha vs Dissertativa)
/// 2. Questões por Dificuldade (Baixo, Médio, Alto)
/// 3. Questões Usadas em Provas (Usadas vs Não Usadas)
class QuestoesEstatisticasPage extends ConsumerWidget {
  final int disciplinaId;
  final String disciplinaNome;

  const QuestoesEstatisticasPage({
    required this.disciplinaId,
    required this.disciplinaNome,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final estatisticasAsync = ref.watch(questaoEstatisticasProvider(disciplinaId));

    return AppPageScaffold(
      title: 'Estatísticas',
      child: estatisticasAsync.when(
        // Estado de carregamento
        loading: () => const Center(
          child: CupertinoActivityIndicator(),
        ),

        // Estado de erro
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIconsRegular.warning,
                size: 60,
                color: colors.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Erro ao carregar estatísticas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.muted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              CupertinoButton.filled(
                onPressed: () => ref.invalidate(questaoEstatisticasProvider(disciplinaId)),
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),

        // Estado de sucesso
        data: (estatisticas) {
          // Se não há questões
          if (estatisticas.totalQuestoes == 0) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    PhosphorIconsRegular.chartBar,
                    size: 60,
                    color: colors.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma questão cadastrada',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Crie questões para visualizar as estatísticas',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            );
          }

          // Exibir gráficos com pull-to-refresh
          return RefreshableScrollView(
            onRefresh: () async {
              ref.invalidate(questaoEstatisticasProvider(disciplinaId));
              await ref.read(questaoEstatisticasProvider(disciplinaId).future);
            },
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Cabeçalho com nome da disciplina
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            PhosphorIconsRegular.book,
                            size: 24,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Disciplina',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  disciplinaNome,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: colors.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Gráficos
                    QuestaoStatisticsCharts(estatisticas: estatisticas),

                    const SizedBox(height: 16),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
