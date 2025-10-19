import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/theme/theme_extensions.dart';

/// Página de visualização de questões de uma matéria específica
///
/// Exibe a lista de questões de uma matéria selecionada.
/// Ao clicar em uma questão, um diálogo é exibido com os detalhes (mock).
class VisualizarQuestoesMateriaPage extends ConsumerWidget {
  final String materia;
  final List<String> questoes;

  const VisualizarQuestoesMateriaPage({
    super.key,
    required this.materia,
    required this.questoes,
  });

  void _showQuestionDetails(BuildContext context, String question) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(question),
        content: const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text(
            'Detalhes da questão mock. Aqui você pode mostrar enunciado, alternativas, etc.',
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

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Voltar',
        middle: Text(materia),
        backgroundColor: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.border,
            width: 0.5,
          ),
        ),
        transitionBetweenRoutes: false,
      ),
      child: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: questoes.length + 1,
          itemBuilder: (context, index) {
            // Primeiro item é o cabeçalho
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Banco de Questões - $materia',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }

            // Questões
            final q = questoes[index - 1];
            return Container(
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
            );
          },
        ),
      ),
    );
  }
}
