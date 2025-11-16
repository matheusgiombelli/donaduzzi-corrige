import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/app_colors.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/home/models/chart_data.dart';
import 'package:donaduzzi_corrige/features/home/widgets/charts/bar_chart_widget.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao_statistics.dart';

/// Widget que exibe os 3 gráficos de estatísticas de questões.
///
/// - Questões por Tipo (Múltipla Escolha vs Dissertativa)
/// - Questões por Dificuldade (Baixo, Médio, Alto)
/// - Questões Usadas em Provas (Usadas vs Não Usadas)
class QuestaoStatisticsCharts extends ConsumerWidget {
  final QuestaoEstatisticas estatisticas;

  const QuestaoStatisticsCharts({
    required this.estatisticas,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final charts = estatisticas.allCharts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Total de questões
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total de Questões',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              Text(
                '${estatisticas.totalQuestoes}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),

        // Gráfico 1: Por Tipo
        _buildChartCard(
          colors: colors,
          chart: charts[0],
        ),

        const SizedBox(height: 16),

        // Gráfico 2: Por Dificuldade
        _buildChartCard(
          colors: colors,
          chart: charts[1],
        ),

        const SizedBox(height: 16),

        // Gráfico 3: Por Uso em Provas
        _buildChartCard(
          colors: colors,
          chart: charts[2],
        ),
      ],
    );
  }

  Widget _buildChartCard({
    required AppColorsBase colors,
    required BarChartData chart,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: BarChartWidget(chartData: chart),
    );
  }
}
