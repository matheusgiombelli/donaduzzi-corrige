import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/widgets/simple_bar_chart.dart';

/// Tela dedicada para visualizacao dos graficos de uma materia.
class QuestoesGraficosMateriaPage extends ConsumerWidget {
  final String materia;
  final Map<String, int> questoesPorMateria;

  const QuestoesGraficosMateriaPage({
    super.key,
    required this.materia,
    required this.questoesPorMateria,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final hasData = questoesPorMateria.isNotEmpty;

    final chartSections = <Widget>[];

    if (!hasData) {
      chartSections.add(
        Container(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.border.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            'Ainda nao ha dados de graficos para esta materia.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.muted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    } else {
      final totalQuestoes = questoesPorMateria.values.fold<int>(
        0,
        (sum, value) => sum + value,
      );

      // Heuristicas simples para ilustrar metricas ate termos dados reais.
      final acertos = (totalQuestoes * 0.64).round();
      final erros = (totalQuestoes * 0.22).round();
      var pendentes = totalQuestoes - acertos - erros;
      if (pendentes < 0) {
        pendentes = 0;
      }

      final desempenhoDistribuicao = <String, int>{
        'Acertos': acertos,
        'Erros': erros,
        'Pendentes': pendentes,
      };

      final primeiraTentativa = (totalQuestoes * 0.52).round();
      final segundaTentativa = (totalQuestoes * 0.28).round();
      var terceiraTentativa =
          totalQuestoes - primeiraTentativa - segundaTentativa;
      if (terceiraTentativa < 0) {
        terceiraTentativa = 0;
      }

      final tentativasDistribuicao = <String, int>{
        '1a tentativa': primeiraTentativa,
        '2a tentativa': segundaTentativa,
        '3+ tentativas': terceiraTentativa,
      };

      chartSections.addAll([
        _buildChartCard(
          ref,
          title: 'Questoes por materia',
          data: questoesPorMateria,
        ),
        const SizedBox(height: 16),
        _buildChartCard(
          ref,
          title: 'Desempenho geral das questoes',
          subtitle: 'Divisao entre acertos, erros e pendencias',
          data: desempenhoDistribuicao,
        ),
        const SizedBox(height: 16),
        _buildChartCard(
          ref,
          title: 'Tentativas ate o acerto',
          subtitle: 'Quantas questoes foram finalizadas por tentativa',
          data: tentativasDistribuicao,
        ),
      ]);
    }

    return AppPageScaffold(
      title: 'Graficos',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Visao geral de $materia',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 16),
          ...chartSections,
        ],
      ),
    );
  }

  Widget _buildChartCard(
    WidgetRef ref, {
    required String title,
    String? subtitle,
    required Map<String, int> data,
  }) {
    final colors = ref.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.border.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: colors.muted,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 260,
            child: SimpleBarChart(
              data: data,
            ),
          ),
        ],
      ),
    );
  }
}
