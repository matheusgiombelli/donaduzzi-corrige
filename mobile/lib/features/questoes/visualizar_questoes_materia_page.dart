import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/theme_extensions.dart';
import '../../core/widgets/scaffolds.dart';
import '../prova/models/question.dart';
import '../prova/widgets/question_list_item.dart';
import 'questoes_graficos_materia_page.dart';

/// Detalhes das questoes de uma materia especifica.
class VisualizarQuestoesMateriaPage extends ConsumerWidget {
  final String materia;
  final List<Question> questoes;
  final Map<String, int> questoesPorMateria;

  const VisualizarQuestoesMateriaPage({
    super.key,
    required this.materia,
    required this.questoes,
    this.questoesPorMateria = const {},
  });

  void _showQuestionDetails(
    BuildContext context,
    WidgetRef ref,
    Question question,
  ) {
    final colors = ref.colors;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (modalContext) => AppPageScaffold(
        title: question.title,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              question.statement,
              style: TextStyle(
                color: colors.text,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            if (question.type == QuestionType.mcq)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: question.alternatives.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final text = entry.value;
                  final isCorrect = question.correctIndex == idx;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          isCorrect
                              ? PhosphorIconsFill.checkCircle
                              : PhosphorIconsRegular.circle,
                          color: isCorrect
                              ? CupertinoColors.systemGreen
                              : colors.muted,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${String.fromCharCode(65 + idx)}) $text',
                            style: TextStyle(color: colors.text),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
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
              (question) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: QuestionListItem(
                  question: question,
                  onTap: () => _showQuestionDetails(context, ref, question),
                  showPreview: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
