import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import '../models/question.dart';

/// Página dedicada para importação de questões do banco de dados
class ImportQuestionsPage extends ConsumerStatefulWidget {
  final List<Question> availableQuestions;

  const ImportQuestionsPage({
    super.key,
    required this.availableQuestions,
  });

  @override
  ConsumerState<ImportQuestionsPage> createState() => _ImportQuestionsPageState();
}

class _ImportQuestionsPageState extends ConsumerState<ImportQuestionsPage> {
  late List<Question> _filteredQuestions;
  final List<Question> _selectedQuestions = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filteredQuestions = widget.availableQuestions;
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _filteredQuestions = widget.availableQuestions
          .where((q) =>
              q.title.toLowerCase().contains(_searchQuery) ||
              q.statement.toLowerCase().contains(_searchQuery))
          .toList();
    });
  }

  void _addQuestion(Question question) {
    setState(() {
      // Cria uma cópia da questão para evitar referência ao mesmo objeto
      final copiedQuestion = Question(
        title: question.title,
        statement: question.statement,
        type: question.type,
        alternatives: List<String>.from(question.alternatives),
        correctIndex: question.correctIndex,
        weight: question.weight,
      );
      _selectedQuestions.add(copiedQuestion);
    });

    // Feedback visual
    showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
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
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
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
            child: _filteredQuestions.isEmpty
                ? Center(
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
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredQuestions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final question = _filteredQuestions[index];
                      return _QuestionImportItem(
                        question: question,
                        onAdd: () => _addQuestion(question),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Widget customizado para exibir questão com botão de adicionar
class _QuestionImportItem extends ConsumerWidget {
  final Question question;
  final VoidCallback onAdd;

  const _QuestionImportItem({
    required this.question,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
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
                Icon(
                  PhosphorIconsFill.fileText,
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    question.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                ),
                CupertinoButton(
                  padding: const EdgeInsets.all(4),
                  minSize: 0,
                  onPressed: onAdd,
                  child: Icon(
                    PhosphorIconsFill.plusCircle,
                    color: colors.primary,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${question.typeLabel()} • Peso: ${question.weightLabel()}',
              style: TextStyle(
                fontSize: 14,
                color: colors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              question.statement.length > 120
                  ? '${question.statement.substring(0, 120)}...'
                  : question.statement,
              style: TextStyle(
                fontSize: 14,
                color: colors.text.withOpacity(0.8),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (question.type == QuestionType.mcq &&
                question.alternatives.isNotEmpty) ...[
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
                    '${question.alternatives.length} alternativas',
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
