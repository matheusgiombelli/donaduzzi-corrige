import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Widget reutilizável para exibir informações de uma questão
/// com estilo Apple-inspired.
class QuestaoListItem extends ConsumerWidget {
  final Questao questao;
  final int? ordem;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onRemove;
  final bool showPreview;
  final double? valorBruto;

  const QuestaoListItem({
    super.key,
    required this.questao,
    this.ordem,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onRemove,
    this.showPreview = true,
    this.valorBruto,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.border.withOpacity(0.5),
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
                  if (ordem != null) ...[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '$ordem',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ] else ...[
                    Icon(
                      PhosphorIconsFill.fileText,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      questao.titulo,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                  ),
                  if (onEdit != null)
                    CupertinoButton(
                      padding: const EdgeInsets.all(4),
                      minSize: 0,
                      onPressed: onEdit,
                      child: Icon(
                        PhosphorIconsRegular.pencilSimple,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                  if (onEdit != null && onDelete != null)
                    const SizedBox(width: 4),
                  if (onDelete != null)
                    CupertinoButton(
                      padding: const EdgeInsets.all(4),
                      minSize: 0,
                      onPressed: onDelete,
                      child: const Icon(
                        PhosphorIconsRegular.trash,
                        color: CupertinoColors.systemRed,
                        size: 20,
                      ),
                    ),
                  if (onRemove != null)
                    CupertinoButton(
                      padding: const EdgeInsets.all(4),
                      minSize: 0,
                      onPressed: onRemove,
                      child: const Icon(
                        PhosphorIconsRegular.x,
                        color: CupertinoColors.systemRed,
                        size: 20,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${questao.tipoLabel} • Peso: ${questao.pesoLabel}',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (valorBruto != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${valorBruto!.toStringAsFixed(2)} pts',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              if (showPreview && questao.enunciado.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  questao.enunciado.length > 80
                      ? '${questao.enunciado.substring(0, 80)}...'
                      : questao.enunciado,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.text.withOpacity(0.8),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (questao.tipoQuestao == TipoQuestao.multiplaEscolha &&
                  questao.alternativas.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${questao.alternativas.length} alternativa${questao.alternativas.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.muted,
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
