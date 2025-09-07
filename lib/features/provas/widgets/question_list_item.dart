// lib/features/provas/widgets/question_list_item.dart
import 'package:flutter/cupertino.dart';
import '../../../core/theme/app_colors.dart';
import '../pages/prova_wizard.dart';

/// Widget reutilizável para exibir informações de uma questão
/// com estilo Apple-inspired
class QuestionListItem extends StatelessWidget {
  final Question question;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showPreview;

  const QuestionListItem({
    super.key,
    required this.question,
    this.onTap,
    this.onDelete,
    this.showPreview = true,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.light.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.light.border.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: CupertinoColors.systemGrey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.doc_text_fill,
                    color: AppColors.light.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      question.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.light.text,
                      ),
                    ),
                  ),
                  if (onDelete != null)
                    CupertinoButton(
                      padding: const EdgeInsets.all(4),
                      minSize: 0,
                      onPressed: onDelete,
                      child: const Icon(
                        CupertinoIcons.trash,
                        color: CupertinoColors.systemRed,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${question.typeLabel()} • Peso: ${question.weightLabel()}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.light.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (showPreview && question.statement.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  question.statement.length > 80
                      ? '${question.statement.substring(0, 80)}...'
                      : question.statement,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.light.text.withOpacity(0.8),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (question.type == QuestionType.mcq &&
                  question.alternatives.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${question.alternatives.length} alternativa${question.alternatives.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.light.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}