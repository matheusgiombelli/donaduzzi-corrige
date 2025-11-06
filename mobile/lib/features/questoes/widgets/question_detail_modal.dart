import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Modal reutilizável para exibir os detalhes de uma questão.
///
/// Mostra o enunciado e as alternativas da questão em um modal fullscreen
/// com design Apple-style usando o modelo real de Questao.
class QuestionDetailModal extends ConsumerWidget {
  final Questao questao;

  const QuestionDetailModal({
    super.key,
    required this.questao,
  });

  /// Exibe o modal de detalhes da questão.
  ///
  /// Uso:
  /// ```dart
  /// QuestionDetailModal.show(context, ref, questao);
  /// ```
  static void show(
    BuildContext context,
    WidgetRef ref,
    Questao questao,
  ) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (context) => QuestionDetailModal(questao: questao),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Detalhes da Questão',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Badges de tipo e peso
          Row(
            children: [
              _buildBadge(
                label: questao.tipoLabel,
                color: colors.primary,
                icon: questao.tipoQuestao == TipoQuestao.multiplaEscolha
                    ? PhosphorIconsRegular.listChecks
                    : PhosphorIconsRegular.notepad,
              ),
              const SizedBox(width: 8),
              _buildBadge(
                label: 'Peso ${questao.pesoLabel}',
                color: _getPesoColor(questao.nivelPeso),
                icon: PhosphorIconsRegular.scales,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Título
          Text(
            questao.titulo,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colors.text,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 16),

          // Enunciado
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              questao.enunciado,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: colors.text,
              ),
            ),
          ),

          // Imagem (se houver)
          if (questao.imagemUrl != null && questao.imagemUrl!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.2),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                questao.imagemUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    color: colors.surface.withValues(alpha: 0.5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          PhosphorIconsRegular.warning,
                          color: colors.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Erro ao carregar imagem',
                          style: TextStyle(color: colors.error),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],

          // Alternativas (se for múltipla escolha)
          if (questao.tipoQuestao == TipoQuestao.multiplaEscolha &&
              questao.alternativas.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Alternativas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 12),
            ...questao.alternativas.map((alternativa) {
              // Converter ordem (1-5) para letra (A-E)
              final letra = String.fromCharCode(64 + alternativa.ordem);
              final isCorrect = alternativa.correta;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? CupertinoColors.systemGreen.withValues(alpha: 0.08)
                      : colors.surface.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCorrect
                        ? CupertinoColors.systemGreen.withValues(alpha: 0.3)
                        : colors.border.withValues(alpha: 0.2),
                    width: isCorrect ? 2 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ícone de alternativa
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? CupertinoColors.systemGreen
                            : colors.muted.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: isCorrect
                            ? const Icon(
                                PhosphorIconsFill.check,
                                color: CupertinoColors.white,
                                size: 18,
                              )
                            : Text(
                                letra,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: colors.text,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Texto da alternativa
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isCorrect)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                'RESPOSTA CORRETA',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: CupertinoColors.systemGreen,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          Text(
                            alternativa.texto,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: colors.text,
                              fontWeight:
                                  isCorrect ? FontWeight.w500 : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          // Espaço no final
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPesoColor(NivelPeso peso) {
    switch (peso) {
      case NivelPeso.baixo:
        return CupertinoColors.systemGreen;
      case NivelPeso.medio:
        return CupertinoColors.systemOrange;
      case NivelPeso.alto:
        return CupertinoColors.systemRed;
    }
  }
}
