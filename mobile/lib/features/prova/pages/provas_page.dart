import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';
import 'package:donaduzzi_corrige/features/prova/services/prova_service.dart';
import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'prova_wizard.dart';
import 'editar_prova_page.dart';
import 'prova_detalhes_page.dart';

/// Página principal de Provas
/// Para ser usada como uma tab no AppTabScaffold
class ProvasPage extends ConsumerStatefulWidget {
  const ProvasPage({super.key});

  @override
  ConsumerState<ProvasPage> createState() => _ProvasPageState();
}

class _ProvasPageState extends ConsumerState<ProvasPage> {
  final _searchController = TextEditingController();
  Disciplina? _filteredDisciplina;
  bool _orderAscending = false; // false = descendente (recente primeiro)

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Header e botão criar prova
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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

                  // Botão customizado "Criar Prova"
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(builder: (_) => const ProvaWizardPage()),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.08),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            PhosphorIconsFill.plusCircle,
                            color: CupertinoColors.white,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Criar Prova',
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

                  const SizedBox(height: 16),

                  // Barra de busca
                  CupertinoTextField(
                    controller: _searchController,
                    placeholder: 'Buscar provas...',
                    prefix: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Icon(
                        PhosphorIconsRegular.magnifyingGlass,
                        color: colors.muted,
                        size: 18,
                      ),
                    ),
                    suffix: _searchController.text.isNotEmpty
                        ? CupertinoButton(
                            padding: const EdgeInsets.only(right: 8),
                            minSize: 0,
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                            child: Icon(
                              PhosphorIconsRegular.x,
                              color: colors.muted,
                              size: 16,
                            ),
                          )
                        : null,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.border),
                    ),
                    style: TextStyle(color: colors.text),
                    placeholderStyle: TextStyle(color: colors.muted),
                    onChanged: (value) {
                      setState(() {}); // Rebuild para aplicar filtro
                    },
                  ),

                  const SizedBox(height: 12),

                  // Filtros e ordenação
                  Row(
                    children: [
                      // Filtro de disciplina
                      Expanded(
                        child: ref.watch(disciplinasProvider).when(
                              data: (disciplinas) {
                                return CupertinoButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () => _showDisciplinaFilter(disciplinas),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _filteredDisciplina != null
                                          ? colors.primary.withOpacity(0.15)
                                          : colors.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _filteredDisciplina != null
                                            ? colors.primary
                                            : colors.border,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          PhosphorIconsRegular.funnel,
                                          color: _filteredDisciplina != null
                                              ? colors.primary
                                              : colors.muted,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            _filteredDisciplina?.nome ?? 'Disciplina',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: _filteredDisciplina != null
                                                  ? colors.primary
                                                  : colors.text,
                                              fontWeight: _filteredDisciplina != null
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                              loading: () => const SizedBox.shrink(),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                      ),

                      const SizedBox(width: 8),

                      // Botão de ordenação
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          setState(() {
                            _orderAscending = !_orderAscending;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _orderAscending
                                    ? PhosphorIconsRegular.sortAscending
                                    : PhosphorIconsRegular.sortDescending,
                                color: colors.text,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _orderAscending ? 'Antigas' : 'Recentes',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'Minhas Provas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),

            // Listagem de provas (scrollable)
            Expanded(
              child: _buildProvasList(ref),
            ),
          ],
        ),
      ),
    );
  }

  void _showDisciplinaFilter(List<Disciplina> disciplinas) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) {
        final colors = ref.colors;
        return Container(
          height: 300,
          color: colors.background,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.border),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: Text(
                        'Limpar',
                        style: TextStyle(color: colors.error),
                      ),
                      onPressed: () {
                        setState(() => _filteredDisciplina = null);
                        Navigator.of(context).pop();
                      },
                    ),
                    Text(
                      'Filtrar por Disciplina',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: Text(
                        'Fechar',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: disciplinas.length,
                  itemBuilder: (context, index) {
                    final disciplina = disciplinas[index];
                    final isSelected = _filteredDisciplina?.id == disciplina.id;

                    return CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        setState(() => _filteredDisciplina = disciplina);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary.withOpacity(0.1)
                              : CupertinoColors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: colors.border.withOpacity(0.5),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                disciplina.nome,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: colors.text,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                CupertinoIcons.checkmark_alt,
                                color: colors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Lista de provas com estados de loading/error/empty.
  Widget _buildProvasList(WidgetRef ref) {
    final colors = ref.colors;
    final provasAsync = ref.watch(provasProvider);

    return provasAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 24),
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          children: [
            Icon(
              PhosphorIconsRegular.warningCircle,
              size: 48,
              color: colors.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Erro ao carregar provas',
              style: TextStyle(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 12),
            CupertinoButton(
              onPressed: () => ref.invalidate(provasProvider),
              child: Text(
                'Tentar Novamente',
                style: TextStyle(color: colors.primary),
              ),
            ),
          ],
        ),
      ),
      data: (provas) {
        // Aplicar filtros e ordenação
        var provasFiltradas = _applyFiltersAndOrdering(provas);

        if (provasFiltradas.isEmpty && provas.isNotEmpty) {
          // Há provas mas nenhuma passou pelos filtros
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    PhosphorIconsRegular.magnifyingGlass,
                    size: 48,
                    color: colors.muted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nenhuma prova encontrada',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tente ajustar os filtros ou a busca',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (provasFiltradas.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    PhosphorIconsRegular.fileText,
                    size: 48,
                    color: colors.muted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nenhuma prova cadastrada',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Clique em "Criar Prova" para começar',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: provasFiltradas.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final prova = provasFiltradas[index];
            return _ProvaCard(prova: prova);
          },
        );
      },
    );
  }

  /// Aplica filtros de busca, disciplina e ordenação às provas.
  List<Prova> _applyFiltersAndOrdering(List<Prova> provas) {
    var resultado = List<Prova>.from(provas);

    // Filtro de busca por texto
    final searchText = _searchController.text.toLowerCase().trim();
    if (searchText.isNotEmpty) {
      resultado = resultado.where((prova) {
        return prova.disciplinaNome.toLowerCase().contains(searchText) ||
            prova.turmaNome.toLowerCase().contains(searchText);
      }).toList();
    }

    // Filtro de disciplina
    if (_filteredDisciplina != null) {
      resultado = resultado.where((prova) {
        return prova.disciplinaNome == _filteredDisciplina!.nome;
      }).toList();
    }

    // Ordenação por data
    resultado.sort((a, b) {
      if (_orderAscending) {
        return a.dataAplicacao.compareTo(b.dataAplicacao);
      } else {
        return b.dataAplicacao.compareTo(a.dataAplicacao);
      }
    });

    return resultado;
  }
}

/// Card individual de prova (com expansão para variações).
class _ProvaCard extends ConsumerStatefulWidget {
  final prova;

  const _ProvaCard({required this.prova});

  @override
  ConsumerState<_ProvaCard> createState() => _ProvaCardState();
}

class _ProvaCardState extends ConsumerState<_ProvaCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final dataFormatada = '${widget.prova.dataAplicacao.day.toString().padLeft(2, '0')}/'
        '${widget.prova.dataAplicacao.month.toString().padLeft(2, '0')}/'
        '${widget.prova.dataAplicacao.year}';

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.border.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card principal
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (_) => EditarProvaPage(prova: widget.prova),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        PhosphorIconsFill.fileText,
                        color: colors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.prova.disciplinaNome} - ${widget.prova.turmaNome}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                            // Badge de variações
                            if (widget.prova.temVariacoes) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${widget.prova.totalVariacoes} variações',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Botão expandir (se tem variações)
                      if (widget.prova.temVariacoes)
                        CupertinoButton(
                          padding: const EdgeInsets.all(4),
                          minSize: 0,
                          onPressed: () {
                            setState(() => _isExpanded = !_isExpanded);
                          },
                          child: Icon(
                            _isExpanded
                                ? PhosphorIconsRegular.caretUp
                                : PhosphorIconsRegular.caretDown,
                            color: colors.primary,
                            size: 20,
                          ),
                        ),
                      // Botão de deletar
                      CupertinoButton(
                        padding: const EdgeInsets.all(4),
                        minSize: 0,
                        onPressed: () => _showDeleteDialog(
                          context,
                          ref,
                          widget.prova.id,
                          widget.prova.temVariacoes,
                          widget.prova.totalVariacoes,
                        ),
                        child: const Icon(
                          PhosphorIconsRegular.trash,
                          color: CupertinoColors.systemRed,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Data: $dataFormatada',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Valor Total: ${widget.prova.valorTotal} pontos',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.prova.questoes.length} questão${widget.prova.questoes.length != 1 ? 'ões' : ''}',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lista de variações (se expandido)
          if (_isExpanded && widget.prova.temVariacoes)
            _buildVariacoesList(colors),
        ],
      ),
    );
  }

  Widget _buildVariacoesList(colors) {
    // Buscar todas as variações do grupo
    final provasAsync = ref.watch(provasProvider);

    return provasAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (_, __) => Container(),
      data: (todasProvas) {
        // Filtrar apenas as variações deste grupo
        final variacoes = todasProvas
            .where((p) => p.grupoProvaId == widget.prova.grupoProvaId)
            .toList()
          ..sort((a, b) => a.variacaoNumero.compareTo(b.variacaoNumero));

        return Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: colors.border.withOpacity(0.3),
              ),
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Variações:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 8),
              ...variacoes.map((variacao) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            variacao.variacaoLabel,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Versão ${variacao.variacaoNumero}',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.text,
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.all(4),
                        minSize: 0,
                        onPressed: () {
                          Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (_) => ProvaDetalhesPage(provaId: variacao.id),
                            ),
                          );
                        },
                        child: Icon(
                          PhosphorIconsRegular.eye,
                          color: colors.primary,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    int provaId,
    bool temVariacoes,
    int totalVariacoes,
  ) {
    final colors = ref.colors;

    final mensagemVariacoes = temVariacoes
        ? '\n\nAtenção: Todas as $totalVariacoes variações serão deletadas!'
        : '';

    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Deletar Prova'),
        content: Text(
          'Tem certeza que deseja deletar esta prova? Esta ação não pode ser desfeita.$mensagemVariacoes',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Deletar'),
            onPressed: () async {
              Navigator.of(dialogContext).pop();

              try {
                final service = ref.read(provaServiceProvider);
                await service.deletarProva(provaId);

                // Invalidar lista para atualizar
                ref.invalidate(provasProvider);

                if (context.mounted) {
                  showCupertinoDialog<void>(
                    context: context,
                    barrierDismissible: true,
                    builder: (ctx) => CupertinoAlertDialog(
                      content: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            color: CupertinoColors.systemGreen,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text('Prova deletada com sucesso'),
                        ],
                      ),
                    ),
                  );

                  // Auto-fechar após 1.5s
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (context.mounted) {
                      Navigator.of(context, rootNavigator: true).pop();
                    }
                  });
                }
              } catch (e) {
                if (context.mounted) {
                  showCupertinoDialog<void>(
                    context: context,
                    builder: (ctx) => CupertinoAlertDialog(
                      title: const Text('Erro'),
                      content: Text('Erro ao deletar prova: ${e.toString()}'),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('OK'),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
