import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/home/pages/periodo_turma_page.dart';
import 'package:donaduzzi_corrige/features/home/widgets/materia_card.dart';
import 'package:donaduzzi_corrige/features/home/providers/statistics_provider.dart';
import 'package:donaduzzi_corrige/features/home/widgets/charts/bar_chart_widget.dart';

/// Página inicial do aplicativo após o login.
///
/// Exibe uma lista de matérias disponíveis e um gráfico de provas por matéria.
/// Esta página é usada como tab no MainShell, portanto não usa AppPageScaffold.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    // Dados mockados - substituir pelos dados reais do backend
    const materias = ['Matéria A', 'Matéria B', 'Matéria C', 'Matéria D'];

    // Buscar estatísticas de provas por matéria via provider
    final provasPorMateriaAsync = ref.watch(provasPorMateriaProvider);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Olá Professor',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 12),

            // Cards de matéria
            ...materias.map(
              (m) => MateriaCard(
                titulo: m,
                onOpen: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => const PeriodoTurmaPage(),
                    settings: RouteSettings(arguments: m),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Card do gráfico
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: colors.border.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: provasPorMateriaAsync.when(
                // Estado de carregamento
                loading: () => const SizedBox(
                  height: 240,
                  child: Center(
                    child: CupertinoActivityIndicator(),
                  ),
                ),
                // Estado de erro
                error: (error, stack) => SizedBox(
                  height: 240,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.exclamationmark_triangle,
                          size: 40,
                          color: colors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Erro ao carregar estatísticas',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.text,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          error.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.muted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                // Estado de sucesso - exibir gráfico
                data: (stats) => BarChartWidget(
                  chartData: stats.chartData,
                  height: 220,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
