// lib/features/provas/pages/prova_wizard.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // <<--- necessário para CircleAvatar, ListTile, Divider
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_page_scaffold.dart';
import '../widgets/question_list_item.dart';
import 'create_question_page.dart';
import 'import_questions_page.dart';

enum QuestionType { mcq, discursive }

enum Weight { low, medium, high }

class Question {
  String title;
  String statement;
  QuestionType type;
  List<String> alternatives;
  int? correctIndex; // só para MCQ
  Weight weight;

  Question({
    required this.title,
    required this.statement,
    required this.type,
    this.alternatives = const [],
    this.correctIndex,
    this.weight = Weight.medium,
  });

  String weightLabel() {
    switch (weight) {
      case Weight.low:
        return 'Baixo';
      case Weight.medium:
        return 'Médio';
      case Weight.high:
        return 'Alto';
    }
  }

  String typeLabel() =>
      type == QuestionType.mcq ? 'Múltipla Escolha' : 'Dissertativa';
}

class ProvaModel {
  String disciplina;
  String turma;
  DateTime data;
  List<Question> questions;

  ProvaModel({
    required this.disciplina,
    required this.turma,
    required this.data,
    this.questions = const [],
  });

  String exportAsText() {
    final buffer = StringBuffer();
    buffer.writeln(
      'Prova: $disciplina - $turma - ${data.toIso8601String().split("T").first}',
    );
    buffer.writeln('-------------------------------');
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      buffer.writeln(
        '${i + 1}. ${q.title} (${q.typeLabel()}, peso: ${q.weightLabel()})',
      );
      buffer.writeln(q.statement);
      if (q.type == QuestionType.mcq) {
        for (var a = 0; a < q.alternatives.length; a++) {
          final marker = (q.correctIndex != null && q.correctIndex == a)
              ? '*'
              : ' ';
          buffer.writeln(
            '  ${String.fromCharCode(65 + a)}$marker) ${q.alternatives[a]}',
          );
        }
      }
      buffer.writeln('');
    }
    return buffer.toString();
  }
}

class ProvaWizardPage extends StatefulWidget {
  const ProvaWizardPage({super.key});

  @override
  State<ProvaWizardPage> createState() => _ProvaWizardPageState();
}

class _ProvaWizardPageState extends State<ProvaWizardPage> {
  int _step = 0;

  // mock de disciplinas/turmas
  final List<String> _disciplinas = ['Matéria A', 'Matéria B', 'Matéria C'];
  final Map<String, List<String>> _turmasPorDisc = {
    'Matéria A': ['Turma 1', 'Turma 2'],
    'Matéria B': ['Turma 1'],
    'Matéria C': ['Turma A', 'Turma B', 'Turma C'],
  };

  // controllers / valores do formulário (step 1)
  String? _selectedDisciplina;
  String? _selectedTurma;
  DateTime _selectedDate = DateTime.now();

  // step 2: lista de questões selecionadas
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

  // validação simples do step1
  bool get _step1Valid => _selectedDisciplina != null && _selectedTurma != null;

  // cria objeto ProvaModel quando necessário
  ProvaModel get _currentProva => ProvaModel(
    disciplina: _selectedDisciplina ?? '—',
    turma: _selectedTurma ?? '—',
    data: _selectedDate,
    questions: List<Question>.from(_selectedQuestions),
  );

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
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        content: Text(text),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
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
    final steps = ['Informações', 'Selecionar Questões', 'Pré-visualizar'];
    return AppPageScaffold(
      title: 'Criar Prova',
      showBackButton: true,
      child: Column(
        children: [
          // indicador de passos simples
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: List.generate(steps.length, (i) {
                final isActive = i == _step;
                return Expanded(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: isActive
                            ? AppColors.light.primary
                            : CupertinoColors.systemGrey.withOpacity(.2),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: CupertinoColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 12,
                          color: isActive
                              ? AppColors.light.primary
                              : CupertinoColors.systemGrey,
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
                // STEP 2: Preview e export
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
                      color: CupertinoColors.systemGrey.withOpacity(.12),
                      onPressed: _prev,
                      child: Text('Anterior', style: TextStyle(color: AppColors.light.primary)),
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

  // STEP 1: Formulário básico
  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Informações da Prova',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          // disciplina -> substituído por seletor modal
          const Text(
            'Disciplina',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          // campo que abre o modal de disciplinas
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
          const Text('Turma', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),

          // campo turma -> abre modal com turmas filtradas pela disciplina selecionada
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
          const Text(
            'Data da prova',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          // --- INÍCIO: botão atualizado do date picker (substitui o antigo) ---
          CupertinoButton(
            padding: const EdgeInsets.symmetric(vertical: 14),
            color: CupertinoColors.systemGrey5,
            onPressed: () {
              showCupertinoModalPopup(
                context: context,
                builder: (BuildContext modalContext) {
                  // Usando lista para garantir mutabilidade no closure
                  final tempDate = [_selectedDate];
                  return Container(
                    height: 320,
                    color: CupertinoColors.systemBackground.resolveFrom(modalContext),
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
                          const Divider(height: 1),
                          // date picker (altera temp enquanto rola)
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
            // exibe a data em dd-mm-aaaa com destaque (melhor leitura)
            child: Text(
              '${_selectedDate.day.toString().padLeft(2, '0')}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.year}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          // --- FIM: botão atualizado do date picker ---
        ],
      ),
    );
  }

  Widget _buildSelectorField({
    required String label,
    required String display,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        // const SizedBox(height: 8),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: CupertinoColors.systemGrey6.resolveFrom(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.light.primary.withOpacity(0.18)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(display, style: const TextStyle(fontSize: 16)),
                ),
                const Icon(CupertinoIcons.chevron_down, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // STEP 2: Selecionar/editar questões
  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Selecionar Questões',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          // ações
          Row(
            children: [
              Expanded(
                child: CupertinoButton.filled(
                  onPressed: _openCreateQuestionModal,
                  child: const Text('Criar Questão', style: TextStyle(color: CupertinoColors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CupertinoButton(
                  color: AppColors.light.primary.withOpacity(.12),
                  onPressed: _openImportModal,
                  child: Text('Importar Questão', style: TextStyle(color: AppColors.light.primary)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _selectedQuestions.isEmpty
                ? const Center(child: Text('Nenhuma questão selecionada.'))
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

  // STEP 3: Visualizar PDF (preview)
  Widget _buildStep3() {
    final prova = _currentProva;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Pré-visualização da Prova',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          
          // Informações resumidas da prova
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.light.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.light.border.withOpacity(0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.doc_text_fill,
                      color: AppColors.light.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${prova.disciplina} - ${prova.turma}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.light.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Data: ${prova.data.day.toString().padLeft(2, '0')}/${prova.data.month.toString().padLeft(2, '0')}/${prova.data.year}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.light.muted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${prova.questions.length} questão${prova.questions.length != 1 ? 'ões' : ''}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.light.muted,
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
                color: CupertinoColors.systemGrey6.resolveFrom(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.light.border,
                  width: 1,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.doc_text,
                      size: 64,
                      color: AppColors.light.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Visualização PDF',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.light.muted,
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
                          color: AppColors.light.muted,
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
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text(q.title)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Text(q.statement),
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
                                ? CupertinoIcons.check_mark_circled_solid
                                : CupertinoIcons.circle,
                            color: isCorrect
                                ? CupertinoColors.systemGreen
                                : CupertinoColors.systemGrey,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${String.fromCharCode(65 + idx)}) $txt',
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
                child: const Text('Fechar', style: TextStyle(color: CupertinoColors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

///// SelectorModal widget adicionado: modal reutilizável com busca/lista
class SelectorModal<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? initial;
  final String Function(T) itemLabel;

  const SelectorModal({
    Key? key,
    required this.title,
    required this.items,
    required this.itemLabel,
    this.initial,
  }) : super(key: key);

  @override
  State<SelectorModal<T>> createState() => _SelectorModalState<T>();
}

class _SelectorModalState<T> extends State<SelectorModal<T>> {
  String filter = '';
  late List<T> filtered;

  @override
  void initState() {
    super.initState();
    filtered = widget.items;
  }

  void _onSearchChanged(String v) {
    setState(() {
      filter = v.toLowerCase();
      filtered = widget.items
          .where((e) => widget.itemLabel(e).toLowerCase().contains(filter))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 460,
      color: CupertinoColors.systemBackground.resolveFrom(context),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Cancelar', style: TextStyle(color: AppColors.light.primary)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        widget.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 60), // Espaço para manter o título centralizado
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CupertinoSearchTextField(onChanged: _onSearchChanged),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('Nenhuma opção encontrada'))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, index) {
                        final item = filtered[index];
                        final label = widget.itemLabel(item);
                        return CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          onPressed: () => Navigator.of(context).pop(item),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  label,
                                  style: TextStyle(fontSize: 16, color: AppColors.light.text),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

