import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/home/providers/provas_home_provider.dart';
import 'package:donaduzzi_corrige/features/prova/widgets/prova_card_widget.dart';

/// Página que exibe as avaliações/provas de uma turma.
///
/// Recebe turmaId, turmaNome e disciplinaNome via construtor.
class AvaliacoesPage extends ConsumerWidget {
  final int turmaId;
  final String turmaNome;
  final String disciplinaNome;

  const AvaliacoesPage({
    super.key,
    required this.turmaId,
    required this.turmaNome,
    required this.disciplinaNome,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    // Buscar provas reais do backend
    final provasAsync = ref.watch(provasByTurmaProvider(turmaId));

    return AppPageScaffold(
      title: 'Avaliações • $turmaNome',
      child: provasAsync.when(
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
                  'Erro ao carregar provas',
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
        data: (provas) {
          if (provas.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIconsRegular.fileX,
                      size: 64,
                      color: colors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhuma prova cadastrada',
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
              Text(
                'Provas',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 12),
              // Usar ProvaCardWidget reutilizável
              // Desabilitar botões de editar e deletar (apenas visualizar)
              ...provas.map(
                (prova) => ProvaCardWidget(
                  prova: prova,
                  showEditButton: false,
                  showDeleteButton: false,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
