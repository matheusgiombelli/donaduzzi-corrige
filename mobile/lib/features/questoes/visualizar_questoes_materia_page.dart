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
                padding: const EdgeInsets.all(6),
                minSize: 0,
                onPressed: hasChartData ? openChartPage : null,
                child: Icon(
                  PhosphorIconsRegular.chartBar,
                  color: hasChartData ? colors.primary : colors.muted,
                  size: 22,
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
              (q) {
                final separatorIndex = q.indexOf(':');
                final title = separatorIndex >= 0
                    ? q.substring(0, separatorIndex).trim()
                    : q.trim();
                final subtitle = separatorIndex >= 0
                    ? q.substring(separatorIndex + 1).trim()
                    : null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.border.withValues(alpha: 0.35),
                    ),
                  ),
                  child: CupertinoButton(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    onPressed: () => _showQuestionDetails(context, q),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                        if (subtitle != null && subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
