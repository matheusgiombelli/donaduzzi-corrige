import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_extensions.dart';
import 'visualizar_questoes_materia_page.dart';
import 'widgets/materia_card.dart';
import 'widgets/simple_bar_chart.dart';

/// Página de Questões - Exibe banco de questões por matéria
///
/// Esta página é usada como uma tab no MainShell e exibe:
/// - Lista de matérias com contagem de questões
/// - Gráfico de barras mostrando a distribuição de questões por matéria
class QuestoesPage extends ConsumerWidget {
  const QuestoesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    // Dados mockados - substituir pelos dados reais do backend
    final List<Map<String, dynamic>> materias = [
      {'nome': 'Matéria A', 'count': 2},
      {'nome': 'Matéria B', 'count': 1},
      {'nome': 'Matéria C', 'count': 0},
      {'nome': 'Matéria D', 'count': 3},
    ];

    final Map<String, int> questoesPorMateria = {
      for (var m in materias) m['nome'] as String: (m['count'] as int)
    };

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Banco de Questões',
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
                titulo: m['nome'] as String,
                count: m['count'] as int,
                onOpen: () {
                  final demoQuestoes = <Map<String, String>>[
                    {
                      'id': '1',
                      'texto': '${m['nome']} - Questão 1: Enunciado exemplo'
                    },
                    {
                      'id': '2',
                      'texto': '${m['nome']} - Questão 2: Enunciado exemplo'
                    },
                  ];

                  final List<String> questoesTextos =
                      demoQuestoes.map((q) => q['texto'] ?? '').toList();

                  Navigator.of(context).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => VisualizarQuestoesMateriaPage(
                        materia: m['nome'] as String,
                        questoes: questoesTextos,
                      ),
                    ),
                  );
                },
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Questões por Matéria',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 240,
                    child: SimpleBarChart(
                      data: questoesPorMateria,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
