import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/core/services/permission_service.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/widgets/materia_card.dart';
import 'criar_disciplina_page.dart';
import 'visualizar_questoes_disciplina_page.dart';

/// Pagina das questoes: lista disciplinas do professor logado.
class QuestoesPage extends ConsumerWidget {
  const QuestoesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final disciplinasAsync = ref.watch(disciplinasProvider);
    final currentUser = ref.watch(userProvider);
    final canCreateDisciplina =
        PermissionService.canCreateDisciplina(currentUser);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: disciplinasAsync.when(
          loading: () => const Center(
            child: CupertinoActivityIndicator(),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Erro ao carregar disciplinas',
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton(
                    onPressed: () => ref.refresh(disciplinasProvider),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          ),
          data: (disciplinas) => RefreshableScrollView(
            onRefresh: () async {
              ref.invalidate(disciplinasProvider);
              await ref.read(disciplinasProvider.future);
            },
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 12),
                    // Botão para criar nova disciplina (apenas coordenadores)
                    if (canCreateDisciplina)
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () async {
                          final result = await Navigator.of(context).push<bool>(
                            CupertinoPageRoute<bool>(
                              builder: (_) => const CriarDisciplinaPage(),
                            ),
                          );

                          if (result == true && context.mounted) {
                            ref.invalidate(disciplinasProvider);
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                CupertinoIcons.add_circled_solid,
                                color: CupertinoColors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Nova Disciplina',
                                style: TextStyle(
                                  color: CupertinoColors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (canCreateDisciplina) const SizedBox(height: 16),
                    if (disciplinas.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colors.border.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Nenhuma disciplina atribuída',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    else
                      ...disciplinas.map(
                        (disciplina) => MateriaCard(
                          titulo: disciplina.nome,
                          count: 0, // Sem contagem por enquanto
                          onOpen: () {
                            // Setar disciplina selecionada
                            ref
                                .read(selectedDisciplinaProvider.notifier)
                                .select(disciplina);

                            Navigator.of(context).push(
                              CupertinoPageRoute<void>(
                                builder: (_) =>
                                    VisualizarQuestoesDisciplinaPage(
                                  disciplina: disciplina,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
