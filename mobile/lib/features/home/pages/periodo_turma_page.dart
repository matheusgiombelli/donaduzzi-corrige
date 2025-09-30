import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/home/pages/avaliacoes_page.dart';

/// Página que exibe os períodos/turmas de uma matéria.
///
/// Recebe a matéria como argumento via RouteSettings.
class PeriodoTurmaPage extends ConsumerWidget {
  const PeriodoTurmaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final materia =
        (ModalRoute.of(context)?.settings.arguments as String?) ?? 'Matéria A';

    // Dados mockados - substituir pelos dados reais do backend
    const turmas = [
      'Período/Turma A',
      'Período/Turma B',
      'Período/Turma C',
      'Período/Turma D',
    ];

    return AppPageScaffold(
      title: materia,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text(
                'Períodos/Turmas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          ...turmas.map(
            (t) => _TurmaListTile(
              titulo: t,
              onTap: () => Navigator.of(context).push(
                CupertinoPageRoute<void>(
                  builder: (_) => const AvaliacoesPage(),
                  settings: RouteSettings(
                    arguments: {'materia': materia, 'turma': t},
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget interno para exibir um item de turma.
class _TurmaListTile extends ConsumerWidget {
  final String titulo;
  final VoidCallback onTap;

  const _TurmaListTile({
    required this.titulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(12),
        onPressed: onTap,
        child: Row(
          children: [
            Icon(
              PhosphorIconsFill.users,
              color: colors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            ),
            Icon(
              PhosphorIconsRegular.caretRight,
              color: colors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
