import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/scaffolds.dart';
import '../../prova/models/question.dart';

/// Modal reutilizável para exibir os detalhes de uma questão.
///
/// Mostra o enunciado e as alternativas da questão em um modal fullscreen.
/// Pode ser usado em qualquer parte do aplicativo onde seja necessário
/// visualizar uma questão de forma detalhada.
class QuestionDetailModal extends ConsumerWidget {
  final Question question;

  const QuestionDetailModal({
    super.key,
    required this.question,
  });

  /// Exibe o modal de detalhes da questão.
  ///
  /// Uso:
  /// ```dart
  /// QuestionDetailModal.show(context, ref, question);
  /// ```
  static void show(
    BuildContext context,
    WidgetRef ref,
    Question question,
  ) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (modalContext) => QuestionDetailModal(question: question),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return AppPageScaffold(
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
    );
  }
}
