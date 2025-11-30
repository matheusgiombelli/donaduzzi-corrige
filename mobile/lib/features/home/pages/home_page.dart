import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/home/pages/periodo_turma_page.dart';
import 'package:donaduzzi_corrige/features/home/providers/disciplinas_home_provider.dart';
import 'package:donaduzzi_corrige/features/home/providers/statistics_provider.dart';
import 'package:donaduzzi_corrige/features/home/widgets/charts/bar_chart_widget.dart';
import 'package:donaduzzi_corrige/features/home/widgets/materia_card.dart';

/// Página inicial do aplicativo após o login.
///
/// Exibe uma lista de matérias disponíveis e um gráfico de provas por matéria.
/// Esta página é usada como tab no MainShell, portanto não usa AppPageScaffold.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    // Buscar usuário logado
    final user = ref.watch(userProvider);
    final nomeUsuario = user?.nome ?? 'Professor';

    // Buscar disciplinas reais do backend
    final disciplinasAsync = ref.watch(disciplinasHomeProvider);

    // Buscar estatísticas de provas por disciplina via provider
    final provasPorMateriaAsync = ref.watch(provasPorMateriaProvider);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Olá, $nomeUsuario',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
            ),

            // Lista de disciplinas
            disciplinasAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CupertinoActivityIndicator()),
                ),
              ),
              error: (error, stack) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.error.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          PhosphorIconsRegular.warningCircle,
                          size: 40,
                          color: colors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Erro ao carregar disciplinas',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colors.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          error.toString(),
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.muted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (disciplinas) {
                if (disciplinas.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              PhosphorIconsRegular.bookOpen,
                              size: 64,
                              color: colors.muted,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Nenhuma disciplina cadastrada',
                              style: TextStyle(
                                fontSize: 16,
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final disciplina = disciplinas[index];
                        return MateriaCard(
                          titulo: disciplina.nome,
                          onOpen: () => Navigator.of(context).push(
                            CupertinoPageRoute<void>(
                              builder: (_) => PeriodoTurmaPage(
                                disciplinaId: disciplina.id,
                                disciplinaNome: disciplina.nome,
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: disciplinas.length,
                    ),
                  ),
                );
              },
            ),

            // Espaçamento antes do gráfico
            const SliverToBoxAdapter(child: SizedBox(height: 18)),

            // Card do gráfico
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: colors.border.withOpacity(0.2),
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
                              PhosphorIconsRegular.warningCircle,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
