import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';

/// Página que exibe as avaliações de um período/turma.
///
/// Recebe matéria e turma como argumentos via RouteSettings.
class AvaliacoesPage extends ConsumerWidget {
  const AvaliacoesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final args =
        (ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?) ??
            {};
    final turma = (args['turma'] as String?) ?? 'Período/Turma A';
    final materia = (args['materia'] as String?) ?? 'Matéria A';

    // Dados mockados - substituir pelos dados reais do backend
    const provas = ['Prova A', 'Prova B', 'Prova C', 'Prova D'];

    return AppPageScaffold(
      title: 'Avaliações • $turma',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Provas',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          ...provas.map(
            (p) => _ProvaCard(
              titulo: p,
              materia: materia,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget interno para exibir um card de prova.
class _ProvaCard extends ConsumerWidget {
  final String titulo;
  final String materia;

  const _ProvaCard({
    required this.titulo,
    required this.materia,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIconsRegular.fileText,
                color: colors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Última modificação: hoje (mock)',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                color: colors.primary,
                borderRadius: BorderRadius.circular(8),
                onPressed: () {
                  // TODO: Implementar visualização da prova
                  showCupertinoDialog<void>(
                    context: context,
                    builder: (dialogContext) => CupertinoAlertDialog(
                      title: const Text('Em desenvolvimento'),
                      content: Text('Visualizar prova: $titulo'),
                      actions: [
                        CupertinoDialogAction(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIconsRegular.eye,
                      size: 18,
                      color: colors.background,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Visualizar',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.background,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                color: colors.secondary,
                borderRadius: BorderRadius.circular(8),
                onPressed: () {
                  // TODO: Implementar correção da prova
                  showCupertinoDialog<void>(
                    context: context,
                    builder: (dialogContext) => CupertinoAlertDialog(
                      title: const Text('Em desenvolvimento'),
                      content: Text('Corrigir prova: $titulo'),
                      actions: [
                        CupertinoDialogAction(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      PhosphorIconsRegular.sealCheck,
                      size: 18,
                      color: colors.background,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Corrigir',
                      style: TextStyle(
                        fontSize: 14,
                        color: colors.background,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
