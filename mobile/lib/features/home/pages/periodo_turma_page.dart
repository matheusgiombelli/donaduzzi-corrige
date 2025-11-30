import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/home/pages/avaliacoes_page.dart';
import 'package:donaduzzi_corrige/features/home/providers/turmas_home_provider.dart';

/// Página que exibe os períodos/turmas de uma disciplina.
///
/// Recebe disciplinaId e disciplinaNome via construtor.
class PeriodoTurmaPage extends ConsumerWidget {
  final int disciplinaId;
  final String disciplinaNome;

  const PeriodoTurmaPage({
    super.key,
    required this.disciplinaId,
    required this.disciplinaNome,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    // Buscar turmas reais do backend
    final turmasAsync = ref.watch(turmasByDisciplinaProvider(disciplinaId));

    return AppPageScaffold(
      title: disciplinaNome,
      child: turmasAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CupertinoActivityIndicator(),
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  PhosphorIconsRegular.warningCircle,
                  size: 64,
                  color: colors.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Erro ao carregar turmas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.muted,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        data: (turmas) {
          if (turmas.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIconsRegular.users,
                      size: 64,
                      color: colors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhuma turma cadastrada',
                      style: TextStyle(
                        fontSize: 16,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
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
                (turma) => _TurmaListTile(
                  titulo: turma.nome,
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => AvaliacoesPage(
                        turmaId: turma.id,
                        turmaNome: turma.nome,
                        disciplinaNome: disciplinaNome,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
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
