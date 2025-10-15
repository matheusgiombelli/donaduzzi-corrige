import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/theme_extensions.dart';
import '../../core/widgets/scaffolds.dart';
import 'questoes_graficos_materia_page.dart';

/// Detalhes das questoes de uma materia especifica.
class VisualizarQuestoesMateriaPage extends ConsumerWidget {
  final String materia;
  final List<String> questoes;
  final Map<String, int> questoesPorMateria;

  const VisualizarQuestoesMateriaPage({
    super.key,
    required this.materia,
    required this.questoes,
    this.questoesPorMateria = const {},
  });

  void _showQuestionDetails(BuildContext context, String question) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(question),
        content: const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text(
            'Detalhes da questao mock. Aqui voce pode mostrar enunciado, alternativas, etc.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Fechar'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    final hasQuestions = questoes.isNotEmpty;
    final hasChartData = questoesPorMateria.isNotEmpty;

    void openChartPage() {
      if (!hasChartData) {
        return;
      }

      Navigator.of(context).push(
        CupertinoPageRoute<void>(
          builder: (_) => QuestoesGraficosMateriaPage(
            materia: materia,
            questoesPorMateria: questoesPorMateria,
          ),
        ),
      );
    }

    return AppPageScaffold(
      title: materia,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Banco de Questoes - $materia',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: hasChartData ? openChartPage : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: hasChartData
                        ? colors.primary.withValues(alpha: 0.12)
                        : colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasChartData
                          ? colors.primary.withValues(alpha: 0.6)
                          : colors.border.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    PhosphorIconsRegular.chartBar,
                    color: hasChartData ? colors.primary : colors.muted,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasQuestions)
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
                'Nenhuma questao cadastrada para esta materia.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (hasQuestions)
            ...questoes.map(
              (q) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: colors.border.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.08),
                  ),
                ),
                child: CupertinoButton(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  onPressed: () => _showQuestionDetails(context, q),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          PhosphorIconsRegular.fileText,
                          color: colors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q,
                          style: TextStyle(
                            fontSize: 16,
                            color: colors.text,
                          ),
                        ),
                      ),
                      Icon(
                        PhosphorIconsRegular.caretRight,
                        color: colors.muted,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
