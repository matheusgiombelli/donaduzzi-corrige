import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';

/// Página dedicada para importação de questões do banco de dados.
///
/// Permite buscar e selecionar questões existentes de uma disciplina
/// para adicionar à prova.
class ImportarQuestoesPage extends ConsumerStatefulWidget {
  final Disciplina? disciplina;

  const ImportarQuestoesPage({
    super.key,
    this.disciplina,
  });

  @override
  ConsumerState<ImportarQuestoesPage> createState() => _ImportarQuestoesPageState();
}

class _ImportarQuestoesPageState extends ConsumerState<ImportarQuestoesPage> {
  final List<Questao> _selectedQuestions = [];
  String _searchQuery = '';
  Timer? _dialogTimer;

  @override
  void dispose() {
    _dialogTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  void _addQuestion(Questao questao) {
    // Cancelar timer anterior se existir
    _dialogTimer?.cancel();

    // Verificar se questão já está selecionada
    if (_isSelected(questao)) {
      // Mostrar diálogo de aviso para duplicata
      showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false, // Impede fechar clicando fora para evitar race condition
        builder: (dialogContext) => CupertinoAlertDialog(
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIconsFill.warning,
                color: CupertinoColors.systemOrange,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text('Questão já selecionada'),
            ],
          ),
        ),
      );

      // Fecha o diálogo automaticamente após 1.5 segundos
      _dialogTimer = Timer(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      });
      return;
    }

    setState(() {
      _selectedQuestions.add(questao);
    });

    // Feedback visual de sucesso
    showCupertinoDialog<void>(
      context: context,
      barrierDismissible: false, // Impede fechar clicando fora para evitar race condition
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PhosphorIconsFill.checkCircle,
              color: CupertinoColors.systemGreen,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text('Questão adicionada'),
          ],
        ),
      ),
    );

    // Fecha o diálogo automaticamente após 1 segundo
    _dialogTimer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }

  void _removeQuestion(Questao questao) {
    setState(() {
      _selectedQuestions.removeWhere((q) => q.id == questao.id);
    });
  }

  bool _isSelected(Questao questao) {
    return _selectedQuestions.any((q) => q.id == questao.id);
  }

  void _finishImport() {
    if (_selectedQuestions.isEmpty) {
      showCupertinoDialog<void>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          content: const Text('Nenhuma questão foi selecionada'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).pop(_selectedQuestions);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    // Buscar questões da disciplina (ou todas se não houver disciplina)
    final questoesAsync = widget.disciplina != null
        ? ref.watch(questoesPorDisciplinaProvider(widget.disciplina!.id))
        : ref.watch(todasQuestoesProvider);

    return AppPageScaffold(
      title: 'Importar Questões',
      showBackButton: true,
      trailingActions: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _finishImport,
          child: Text(
            'Concluir',
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
      child: Column(
        children: [
          // Barra de pesquisa
          Padding(
            padding: const EdgeInsets.all(16),
            child: CupertinoSearchTextField(
              placeholder: 'Buscar questões...',
              onChanged: _onSearchChanged,
              style: TextStyle(color: colors.text),
              prefixIcon: Icon(
                PhosphorIconsRegular.magnifyingGlass,
                color: colors.muted,
              ),
            ),
          ),

          // Contador de questões selecionadas
          if (_selectedQuestions.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(
                    color: colors.border.withOpacity(0.3),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    PhosphorIconsFill.checkCircle,
                    color: colors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_selectedQuestions.length} questão${_selectedQuestions.length != 1 ? 'ões' : ''} selecionada${_selectedQuestions.length != 1 ? 's' : ''}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),

          // Lista de questões disponíveis
          Expanded(
            child: questoesAsync.when(
              loading: () => const Center(
                child: CupertinoActivityIndicator(),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        PhosphorIconsRegular.warning,
                        size: 64,
                        color: colors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Erro ao carregar questões',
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
                    ],
                  ),
                ),
              ),
              data: (questoes) {
                // Filtrar questões por busca
                final filteredQuestions = _searchQuery.isEmpty
                    ? questoes
                    : questoes
                        .where((q) =>
                            q.titulo.toLowerCase().contains(_searchQuery) ||
                            q.enunciado.toLowerCase().contains(_searchQuery))
                        .toList();

                if (filteredQuestions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          PhosphorIconsRegular.magnifyingGlass,
                          size: 64,
                          color: colors.muted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Nenhuma questão disponível'
                              : 'Nenhuma questão encontrada',
                          style: TextStyle(
                            fontSize: 16,
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredQuestions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final questao = filteredQuestions[index];
                    final isSelected = _isSelected(questao);

                    return _QuestaoImportItem(
                      questao: questao,
                      isSelected: isSelected,
                      onAdd: () => _addQuestion(questao),
                      onRemove: () => _removeQuestion(questao),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget customizado para exibir questão com botão de adicionar/remover.
class _QuestaoImportItem extends ConsumerWidget {
  final Questao questao;
  final bool isSelected;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _QuestaoImportItem({
    required this.questao,
    required this.isSelected,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? colors.primary.withOpacity(0.08)
            : colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? colors.primary.withOpacity(0.5)
              : colors.border.withOpacity(0.5),
          width: isSelected ? 2 : 1,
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
                        questao.titulo,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGreen.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: CupertinoColors.systemGreen.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            'Selecionada',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.systemGreen.darkColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.all(4),
                  minSize: 0,
                  onPressed: isSelected ? onRemove : onAdd,
                  child: Icon(
                    isSelected
                        ? PhosphorIconsFill.checkCircle
                        : PhosphorIconsFill.plusCircle,
                    color: isSelected
                        ? CupertinoColors.systemGreen
                        : colors.primary,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${questao.tipoLabel} • Peso: ${questao.pesoLabel}',
              style: TextStyle(
                fontSize: 14,
                color: colors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              questao.enunciado.length > 120
                  ? '${questao.enunciado.substring(0, 120)}...'
                  : questao.enunciado,
              style: TextStyle(
                fontSize: 14,
                color: colors.text.withOpacity(0.8),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (questao.tipoQuestao == TipoQuestao.multiplaEscolha &&
                questao.alternativas.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    PhosphorIconsRegular.listBullets,
                    size: 14,
                    color: colors.muted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${questao.alternativas.length} alternativas',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.muted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
