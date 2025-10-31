import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/prova/models/question.dart';

/// Página dedicada para criação de questões com design Apple-inspired
class CreateQuestionPage extends ConsumerStatefulWidget {
  final void Function(Question)? onSave;
  final Question? initialQuestion;

  const CreateQuestionPage({
    super.key,
    this.onSave,
    this.initialQuestion,
  });

  @override
  ConsumerState<CreateQuestionPage> createState() => _CreateQuestionPageState();
}

class _CreateQuestionPageState extends ConsumerState<CreateQuestionPage> {
  final _titleController = TextEditingController();
  final _statementController = TextEditingController();
  QuestionType _type = QuestionType.mcq;
  Weight _weight = Weight.medium;
  bool get _isEditing => widget.initialQuestion != null;

  // alternativas para MCQ
  final List<TextEditingController> _altControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  int? _correctIndex = 0;

  // mock para upload de foto
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuestion;
    if (initial != null) {
      _titleController.text = initial.title;
      _statementController.text = initial.statement;
      _type = initial.type;
      _weight = initial.weight;

      if (initial.type == QuestionType.mcq) {
        for (var i = 0; i < _altControllers.length; i++) {
          final value =
              i < initial.alternatives.length ? initial.alternatives[i] : '';
          _altControllers[i].text = value;
        }
        final initialIndex = initial.correctIndex ?? 0;
        if (initialIndex >= 0 && initialIndex < _altControllers.length) {
          _correctIndex = initialIndex;
        } else {
          _correctIndex = 0;
        }
      } else {
        for (final controller in _altControllers) {
          controller.clear();
        }
        _correctIndex = null;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _statementController.dispose();
    for (final controller in _altControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showMessage(String message) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  void _handlePhotoUpload() {
    _showMessage('Upload de fotos será implementado em breve (mock)');
    setState(() {
      _selectedImagePath = 'mock_image_path.jpg';
    });
  }

  void _createQuestion() {
    final title = _titleController.text.trim();
    final statement = _statementController.text.trim();

    if (title.isEmpty || statement.isEmpty) {
      _showMessage('Preencha o título e o enunciado');
      return;
    }

    if (_type == QuestionType.mcq) {
      final alternatives =
          _altControllers.map((controller) => controller.text.trim()).toList();

      final hasInvalidAlternative = alternatives.any((alt) => alt.isEmpty);
      if (hasInvalidAlternative ||
          alternatives.length != _altControllers.length) {
        _showMessage('Preencha todas as 5 alternativas');
        return;
      }

      if (_correctIndex == null ||
          _correctIndex! < 0 ||
          _correctIndex! >= alternatives.length) {
        _showMessage('Selecione a alternativa correta');
        return;
      }

      final question = Question(
        title: title,
        statement: statement,
        type: QuestionType.mcq,
        alternatives: alternatives,
        correctIndex: _correctIndex,
        weight: _weight,
      );

      if (widget.onSave != null) {
        widget.onSave!(question);
      } else {
        Navigator.of(context).pop(question);
      }
    } else {
      final question = Question(
        title: title,
        statement: statement,
        type: QuestionType.discursive,
        alternatives: const [],
        correctIndex: null,
        weight: _weight,
      );

      if (widget.onSave != null) {
        widget.onSave!(question);
      } else {
        Navigator.of(context).pop(question);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final pageTitle = _isEditing ? 'Editar Questão' : 'Nova Questão';
    final actionLabel = _isEditing ? 'Salvar Questão' : 'Criar Questão';

    return AppPageScaffold(
      title: pageTitle,
      showBackButton: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Seção: Título
          _buildSectionLabel('Título'),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _titleController,
            placeholder: 'Ex: Questão sobre algoritmos',
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withOpacity(0.3),
              ),
            ),
            style: TextStyle(color: colors.text),
            placeholderStyle: TextStyle(color: colors.muted),
          ),

          const SizedBox(height: 20),

          // Seção: Enunciado
          _buildSectionLabel('Enunciado'),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _statementController,
            placeholder: 'Descreva a questão em detalhes...',
            maxLines: 5,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withOpacity(0.3),
              ),
            ),
            style: TextStyle(color: colors.text),
            placeholderStyle: TextStyle(color: colors.muted),
          ),

          const SizedBox(height: 20),

          // Seção: Tipo da Questão
          _buildSectionLabel('Tipo da Questão'),
          const SizedBox(height: 8),
          CupertinoSlidingSegmentedControl<QuestionType>(
            groupValue: _type,
            children: {
              QuestionType.mcq: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Múltipla Escolha',
                  style: TextStyle(
                    fontSize: 15,
                    color: _type == QuestionType.mcq
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              QuestionType.discursive: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Dissertativa',
                  style: TextStyle(
                    fontSize: 15,
                    color: _type == QuestionType.discursive
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
            },
            onValueChanged: (value) {
              if (value != null) {
                setState(() {
                  _type = value;
                  if (_type == QuestionType.mcq) {
                    _correctIndex ??= 0;
                  } else {
                    _correctIndex = null;
                  }
                });
              }
            },
            thumbColor: colors.primary,
            backgroundColor: colors.surface,
          ),

          const SizedBox(height: 20),

          // Seção: Peso
          _buildSectionLabel('Peso'),
          const SizedBox(height: 8),
          CupertinoSlidingSegmentedControl<Weight>(
            groupValue: _weight,
            children: {
              Weight.low: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Baixo',
                  style: TextStyle(
                    fontSize: 15,
                    color: _weight == Weight.low
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              Weight.medium: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Médio',
                  style: TextStyle(
                    fontSize: 15,
                    color: _weight == Weight.medium
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              Weight.high: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Alto',
                  style: TextStyle(
                    fontSize: 15,
                    color: _weight == Weight.high
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
            },
            onValueChanged: (value) {
              if (value != null) {
                setState(() => _weight = value);
              }
            },
            thumbColor: colors.primary,
            backgroundColor: colors.surface,
          ),

          const SizedBox(height: 20),

          // Seção: Upload de Foto (mock)
          _buildSectionLabel('Imagem (opcional)'),
          const SizedBox(height: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _handlePhotoUpload,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    PhosphorIconsRegular.camera,
                    color: colors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _selectedImagePath == null
                        ? 'Adicionar Foto'
                        : 'Foto selecionada',
                    style: TextStyle(
                      fontSize: 16,
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Seção: Alternativas (somente para MCQ)
          if (_type == QuestionType.mcq) ...[
            _buildSectionLabel('Alternativas'),
            const SizedBox(height: 8),
            Text(
              'Selecione a alternativa correta',
              style: TextStyle(
                fontSize: 13,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _altControllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _correctIndex = i),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _correctIndex == i
                                ? colors.primary
                                : CupertinoColors.systemGrey,
                            width: 2,
                          ),
                          color: _correctIndex == i
                              ? colors.primary
                              : CupertinoColors.white,
                        ),
                        child: _correctIndex == i
                            ? Icon(
                                PhosphorIconsRegular.check,
                                size: 14,
                                color: CupertinoColors.white,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CupertinoTextField(
                        controller: _altControllers[i],
                        placeholder:
                            'Alternativa ${String.fromCharCode(65 + i)}',
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: colors.border.withOpacity(0.3),
                          ),
                        ),
                        style: TextStyle(color: colors.text),
                        placeholderStyle: TextStyle(color: colors.muted),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 24),

          // Botão Criar Questão
          CupertinoButton.filled(
            onPressed: _createQuestion,
            child: Text(
              actionLabel,
              style: const TextStyle(
                color: CupertinoColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    final colors = ref.colors;

    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: colors.text,
      ),
    );
  }
}
