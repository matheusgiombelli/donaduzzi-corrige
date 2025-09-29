import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import '../models/question.dart';
import '../widgets/question_list_item.dart';
import '../widgets/selector_modal.dart';
import 'create_question_page.dart';
import 'import_questions_page.dart';

/// Wizard para criar uma prova (processo de 3 etapas)
class ProvaWizardPage extends ConsumerStatefulWidget {
  const ProvaWizardPage({super.key});

  @override
  ConsumerState<ProvaWizardPage> createState() => _ProvaWizardPageState();
}

class _ProvaWizardPageState extends ConsumerState<ProvaWizardPage> {
  int _step = 0;

  // mock de disciplinas/turmas
  final List<String> _disciplinas = ['Matéria A', 'Matéria B', 'Matéria C'];
  final Map<String, List<String>> _turmasPorDisc = {
    'Matéria A': ['Turma 1', 'Turma 2'],
    'Matéria B': ['Turma 1'],
    'Matéria C': ['Turma A', 'Turma B', 'Turma C'],
  };

  // controllers / valores do formulário (step 0)
  String? _selectedDisciplina;
  String? _selectedTurma;
  DateTime _selectedDate = DateTime.now();

  // step 1: lista de questões selecionadas
  final List<Question> _selectedQuestions = [];

  // mock banco de questões para import
  final List<Question> _mockBanco = [
    Question(
      title: 'Questão: ligar o PC',
      statement:
          'Para ligar um computador corretamente, qual ação é necessária?',
      type: QuestionType.mcq,
      alternatives: [
        'Ligar a tomada',
        'Verificar chaves',
        'Ligar monitor',
        'Apertar botão',
      ],
      correctIndex: 1,
      weight: Weight.medium,
    ),
    Question(
      title: 'Questão dissertativa sobre SO',
      statement: 'Explique o papel do sistema operacional em um computador.',
      type: QuestionType.discursive,
      weight: Weight.high,
    ),
  ];

  // validação simples do step 0
  bool get _step1Valid => _selectedDisciplina != null && _selectedTurma != null;

  void _next() {
    if (_step == 0 && !_step1Valid) {
      _showMessage('Preencha disciplina e turma antes de prosseguir.');
      return;
    }
    if (_step < 2) setState(() => _step++);
  }

  void _prev() {
    if (_step > 0) setState(() => _step--);
  }

  void _showMessage(String text) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Text(text),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  // adicionar questão (criada manualmente) - navega para página dedicada
  void _openCreateQuestionModal() async {
    final question = await Navigator.of(context).push<Question>(
      CupertinoPageRoute(
        builder: (_) => const CreateQuestionPage(),
      ),
    );
    if (question != null) {
      setState(() => _selectedQuestions.add(question));
    }
  }

  // importar questões do mock banco - navega para página dedicada
  void _openImportModal() async {
    final questions = await Navigator.of(context).push<List<Question>>(
      CupertinoPageRoute(
        builder: (_) => ImportQuestionsPage(
          availableQuestions: _mockBanco,
        ),
      ),
    );
    if (questions != null && questions.isNotEmpty) {
      setState(() => _selectedQuestions.addAll(questions));
    }
  }

  // salva a prova e retorna para a tela principal
  Future<void> _saveProva() async {
    _showMessage(
      'Prova salva com sucesso! Ela estará disponível em "Minhas Provas".',
    );
    // Aguarda um momento para mostrar a mensagem antes de voltar
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  // remover questão
  void _removeQuestionAt(int index) {
    setState(() => _selectedQuestions.removeAt(index));
  }

  @override
  void initState() {
    super.initState();
    // valores iniciais
    _selectedDisciplina = _disciplinas.first;
    _selectedTurma = _turmasPorDisc[_selectedDisciplina!]!.first;
  }

  // helper genérico que abre modal de seleção com busca
  Future<T?> _showSelectorModal<T>({
    required String title,
    required List<T> items,
    required String Function(T) itemLabel,
    T? initial,
  }) {
    return showCupertinoModalPopup<T?>(
      context: context,
      builder: (ctx) {
        return SelectorModal<T>(
          title: title,
          items: items,
          itemLabel: itemLabel,
          initial: initial,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final steps = ['Informações', 'Selecionar Questões', 'Pré-visualizar'];

    return AppPageScaffold(
      title: 'Criar Prova',
      showBackButton: true,
      child: Column(
        children: [
          // indicador de passos simples (sem Material CircleAvatar)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: List.generate(steps.length, (i) {
                final isActive = i == _step;
                return Expanded(
                  child: Column(
                    children: [
                      // Círculo customizado (substitui CircleAvatar)
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? colors.primary
                              : colors.muted.withOpacity(.2),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: CupertinoColors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 12,
                          color: isActive ? colors.primary : colors.muted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: IndexedStack(
              index: _step,
              children: [
                // STEP 0: Informações da prova
                _buildStep1(),
                // STEP 1: Selecionar/editar questões
                _buildStep2(),
                // STEP 2: Preview
                _buildStep3(),
              ],
            ),
          ),

          // botões prev/next na base
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: CupertinoButton(
                      color: colors.muted.withOpacity(.12),
                      onPressed: _prev,
                      child: Text(
                        'Anterior',
                        style: TextStyle(color: colors.primary),
                      ),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  child: CupertinoButton.filled(
                    onPressed: _step == 2 ? _saveProva : _next,
                    child: Text(
                      _step == 2 ? 'Salvar' : 'Próximo',
                      style: const TextStyle(color: CupertinoColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 0: Formulário básico
  Widget _buildStep1() {
    final colors = ref.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        children: [
          const SizedBox(height: 8),
          Text(
            'Informações da Prova',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 12),

          // disciplina
          Text(
            'Disciplina',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          _buildSelectorField(
            label: 'Disciplina',
            display: _selectedDisciplina ?? 'Selecione a disciplina',
            onTap: () async {
              final escolha = await _showSelectorModal<String>(
                title: 'Selecionar Disciplina',
                items: _disciplinas,
                itemLabel: (s) => s,
                initial: _selectedDisciplina,
              );
              if (escolha != null) {
                setState(() {
                  _selectedDisciplina = escolha;
                  // atualiza turmas disponíveis
                  final turmas = _turmasPorDisc[escolha] ?? [];
                  _selectedTurma = turmas.isNotEmpty ? turmas.first : null;
                });
              }
            },
          ),

          const SizedBox(height: 12),
          Text(
            'Turma',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),

          // turma
          _buildSelectorField(
            label: 'Turma',
            display: _selectedTurma ?? 'Selecione a turma',
            onTap: () async {
              final available = _selectedDisciplina != null
                  ? (_turmasPorDisc[_selectedDisciplina!] ?? [])
                  : <String>[];
              final escolha = await _showSelectorModal<String>(
                title: 'Selecionar Turma',
                items: available,
                itemLabel: (s) => s,
                initial: _selectedTurma,
              );
              if (escolha != null) {
                setState(() => _selectedTurma = escolha);
              }
            },
          ),

          const SizedBox(height: 12),
          Text(
            'Data da prova',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),

          // date picker
          CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: colors.surface,
            onPressed: () {
              showCupertinoModalPopup<void>(
                context: context,
                builder: (modalContext) {
                  final tempDate = [_selectedDate];
                  return Container(
                    height: 320,
                    color: colors.background,
                    child: SafeArea(
                      top: false,
                      child: Column(
                        children: [
                          // barra com cancelar / ok
                          SizedBox(
                            height: 44,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CupertinoButton(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: const Text('Cancelar'),
                                  onPressed: () => Navigator.of(modalContext).pop(),
                                ),
                                CupertinoButton(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: const Text('OK'),
                                  onPressed: () {
                                    setState(() => _selectedDate = tempDate[0]);
                                    Navigator.of(modalContext).pop();
                                  },
                                ),
                              ],
                            ),
                          ),
                          // Divider substituto (linha fina)
                          Container(
                            height: 0.5,
                            color: colors.border,
                          ),
                          // date picker
                          Expanded(
                            child: CupertinoDatePicker(
                              mode: CupertinoDatePickerMode.date,
                              initialDateTime: _selectedDate,
                              onDateTimeChanged: (dt) {
                                tempDate[0] = dt;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            child: Text(
              '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectorField({
    required String label,
    required String display,
    required VoidCallback onTap,
  }) {
    final colors = ref.colors;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.primary.withOpacity(0.18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                display,
                style: TextStyle(fontSize: 16, color: colors.text),
              ),
            ),
            Icon(
              PhosphorIconsRegular.caretDown,
              size: 20,
              color: colors.muted,
            ),
          ],
        ),
      ),
    );
  }

  // STEP 1: Selecionar/editar questões
  Widget _buildStep2() {
    final colors = ref.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Text(
            'Selecionar Questões',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 10),
          // ações
          Row(
            children: [
              Expanded(
                child: CupertinoButton.filled(
                  onPressed: _openCreateQuestionModal,
                  child: const Text(
                    'Criar Questão',
                    style: TextStyle(color: CupertinoColors.white),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoButton(
                  color: colors.primary.withOpacity(.12),
                  onPressed: _openImportModal,
                  child: Text(
                    'Importar Questão',
                    style: TextStyle(color: colors.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _selectedQuestions.isEmpty
                ? Center(
                    child: Text(
                      'Nenhuma questão selecionada.',
                      style: TextStyle(color: colors.muted),
                    ),
                  )
                : ListView.separated(
                    itemCount: _selectedQuestions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final q = _selectedQuestions[i];
                      return QuestionListItem(
                        question: q,
                        onTap: () => _showQuestionDetail(q),
                        onDelete: () => _removeQuestionAt(i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // STEP 2: Visualizar (preview)
  Widget _buildStep3() {
    final colors = ref.colors;
    final disciplina = _selectedDisciplina ?? '—';
    final turma = _selectedTurma ?? '—';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Text(
            'Pré-visualização da Prova',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 12),

          // Informações resumidas da prova
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withOpacity(0.5),
              ),
            ),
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
                        '$disciplina - $turma',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Data: ${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_selectedQuestions.length} questão${_selectedQuestions.length != 1 ? 'ões' : ''}',
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // PDF Preview Placeholder
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border,
                  width: 1,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIconsRegular.fileText,
                      size: 64,
                      color: colors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Visualização PDF',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'A pré-visualização em PDF será implementada em breve',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showQuestionDetail(Question q) {
    final colors = ref.colors;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text(q.title)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(
                q.statement,
                style: TextStyle(color: colors.text),
              ),
              const SizedBox(height: 12),
              if (q.type == QuestionType.mcq)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: q.alternatives.asMap().entries.map((e) {
                    final idx = e.key;
                    final txt = e.value;
                    final isCorrect = q.correctIndex == idx;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            isCorrect
                                ? PhosphorIconsFill.checkCircle
                                : PhosphorIconsRegular.circle,
                            color: isCorrect
                                ? CupertinoColors.systemGreen
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${String.fromCharCode(65 + idx)}) $txt',
                              style: TextStyle(color: colors.text),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 18),
              CupertinoButton.filled(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Fechar',
                  style: TextStyle(color: CupertinoColors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
