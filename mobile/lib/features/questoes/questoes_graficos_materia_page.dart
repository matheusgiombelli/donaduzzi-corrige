import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_extensions.dart';
import '../../core/widgets/scaffolds.dart';
import 'widgets/simple_bar_chart.dart';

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
          if (!hasData)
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
            )
          else
            Container(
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
                    'Questoes por materia',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 260,
                    child: SimpleBarChart(
                      data: questoesPorMateria,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
