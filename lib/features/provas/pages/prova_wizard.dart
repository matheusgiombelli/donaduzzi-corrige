// lib/features/provas/pages/prova_wizard.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // <<--- necessário para CircleAvatar, ListTile, Divider
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_page_scaffold.dart';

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

  // adicionar questão (criada manualmente)
  void _openCreateQuestionModal() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text('Criar Questão'),
        ),
        child: SafeArea(
          child: _CreateQuestionForm(
            onCreate: (q) {
              setState(() => _selectedQuestions.add(q));
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
    );
  }

  // importar questões do mock banco
  void _openImportModal() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: const Text('Importar Questões'),
        message: const Text('Selecione questões para importar (mock)'),
        actions: _mockBanco
            .map(
              (q) => CupertinoActionSheetAction(
                onPressed: () {
                  setState(() {
                    // adiciona uma cópia para evitar referência ao mesmo objeto
                    _selectedQuestions.add(
                      Question(
                        title: q.title,
                        statement: q.statement,
                        type: q.type,
                        alternatives: List<String>.from(q.alternatives),
                        correctIndex: q.correctIndex,
                        weight: q.weight,
                      ),
                    );
                  });
                  Navigator.of(context).pop();
                },
                child: Text('${q.title} (${q.typeLabel()})'),
              ),
            )
            .toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ),
    );
  }

  // exporta como texto e copia para clipboard (mock de "export/compartilhar")
  Future<void> _exportProva() async {
    final text = _currentProva.exportAsText();
    await Clipboard.setData(ClipboardData(text: text));
    _showMessage('Exportado como texto e copiado para clipboard (mock).');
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
                    onPressed: _step == 2 ? _exportProva : _next,
                    child: Text(
                      _step == 2 ? 'Exportar / Concluir' : 'Próximo',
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
              DateTime temp =
                  _selectedDate; // valor temporário até o usuário confirmar
              showCupertinoModalPopup(
                context: context,
                builder: (_) => Container(
                  height: 320,
                  color: CupertinoColors.systemBackground.resolveFrom(context),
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
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              CupertinoButton(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: const Text('OK'),
                                onPressed: () {
                                  setState(
                                    () => _selectedDate = temp,
                                  ); // aplica a escolha
                                  Navigator.of(context).pop();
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
                            onDateTimeChanged: (dt) => temp = dt,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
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
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final q = _selectedQuestions[i];
                      return Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x11000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          title: Text(
                            q.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${q.typeLabel()} • Peso: ${q.weightLabel()}',
                          ),
                          trailing: CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            onPressed: () => _removeQuestionAt(i),
                            child: const Icon(
                              CupertinoIcons.trash,
                              color: CupertinoColors.systemRed,
                            ),
                          ),
                          onTap: () => _showQuestionDetail(q),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // STEP 3: Visualizar e exportar
  Widget _buildStep3() {
    final prova = _currentProva;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        children: [
          const SizedBox(height: 8),
          const Text(
            'Pré-visualizar Prova',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Disciplina: ${prova.disciplina}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text('Turma: ${prova.turma}'),
                const SizedBox(height: 6),
                Text('Data: ${prova.data.toIso8601String().split("T").first}'),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                ...prova.questions.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final q = entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${idx + 1}. ${q.title}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(q.statement),
                        if (q.type == QuestionType.mcq) ...[
                          const SizedBox(height: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: q.alternatives.asMap().entries.map((
                              altEntry,
                            ) {
                              final ai = altEntry.key;
                              final text = altEntry.value;
                              final mark = (q.correctIndex == ai)
                                  ? ' (correta)'
                                  : '';
                              return Text(
                                '${String.fromCharCode(65 + ai)}) $text$mark',
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text('Peso: ${q.weightLabel()}'),
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CupertinoButton.filled(
            onPressed: _exportProva,
            child: const Text('Exportar e copiar para clipboard', style: TextStyle(color: CupertinoColors.white)),
          ),
          const SizedBox(height: 12),
          CupertinoButton(
            color: CupertinoColors.systemGrey.withOpacity(.12),
            onPressed: () {
              _showMessage(
                'Prova finalizada (mock). Você pode implementar salvar/print/export real aqui.',
              );
            },
            child: Text('Finalizar (mock)', style: TextStyle(color: AppColors.light.primary)),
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

///// Formulário para criar uma nova questão (usado no modal).
class _CreateQuestionForm extends StatefulWidget {
  final void Function(Question) onCreate;
  const _CreateQuestionForm({required this.onCreate});

  @override
  State<_CreateQuestionForm> createState() => _CreateQuestionFormState();
}

class _CreateQuestionFormState extends State<_CreateQuestionForm> {
  final _titleController = TextEditingController();
  final _statementController = TextEditingController();
  QuestionType _type = QuestionType.mcq;
  Weight _weight = Weight.medium;

  // alternativas temporárias
  final List<TextEditingController> _altControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  int? _correctIndex = 0;

  void _create() {
    final title = _titleController.text.trim();
    final statement = _statementController.text.trim();
    if (title.isEmpty || statement.isEmpty) {
      _show('Preencha título e enunciado');
      return;
    }
    if (_type == QuestionType.mcq) {
      final alts = _altControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (alts.length < 2) {
        _show('Adicione pelo menos 2 alternativas.');
        return;
      }
      if (_correctIndex == null || _correctIndex! >= alts.length) {
        _show('Selecione a alternativa correta.');
        return;
      }
      final q = Question(
        title: title,
        statement: statement,
        type: QuestionType.mcq,
        alternatives: alts,
        correctIndex: _correctIndex,
        weight: _weight,
      );
      widget.onCreate(q);
    } else {
      final q = Question(
        title: title,
        statement: statement,
        type: QuestionType.discursive,
        alternatives: const [],
        correctIndex: null,
        weight: _weight,
      );
      widget.onCreate(q);
    }
  }

  void _show(String msg) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        content: Text(msg),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var c in _altControllers) c.dispose();
    _titleController.dispose();
    _statementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: ListView(
        children: [
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _titleController,
            placeholder: 'Título da questão',
          ),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _statementController,
            placeholder: 'Enunciado',
            maxLines: 5,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tipo da questão',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          CupertinoSegmentedControl<QuestionType>(
            groupValue: _type,
            children: {
              QuestionType.mcq: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text('Múltipla Escolha', style: TextStyle(color: _type == QuestionType.mcq ? CupertinoColors.white : CupertinoColors.black)),
              ),
              QuestionType.discursive: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text('Dissertativa', style: TextStyle(color: _type == QuestionType.discursive ? CupertinoColors.white : CupertinoColors.black)),
              ),
            },
            onValueChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: 8),
          const Text('Peso', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          CupertinoSegmentedControl<Weight>(
            groupValue: _weight,
            children: {
              Weight.low: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text('Baixo', style: TextStyle(color: _weight == Weight.low ? CupertinoColors.white : CupertinoColors.black)),
              ),
              Weight.medium: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text('Médio', style: TextStyle(color: _weight == Weight.medium ? CupertinoColors.white : CupertinoColors.black)),
              ),
              Weight.high: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text('Alto', style: TextStyle(color: _weight == Weight.high ? CupertinoColors.white : CupertinoColors.black)),
              ),
            },
            onValueChanged: (v) => setState(() => _weight = v),
          ),
          const SizedBox(height: 12),
          if (_type == QuestionType.mcq) ...[
            const Text(
              'Alternativas',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < _altControllers.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    CupertinoRadioChoice<int>(
                      value: i,
                      groupValue: _correctIndex ?? 0,
                      onChanged: (v) => setState(() => _correctIndex = v),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CupertinoTextField(
                        controller: _altControllers[i],
                        placeholder:
                            'Alternativa ${String.fromCharCode(65 + i)}',
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
          CupertinoButton.filled(
            onPressed: _create,
            child: const Text('Criar questão', style: TextStyle(color: CupertinoColors.white)),
          ),
          const SizedBox(height: 12),
          CupertinoButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancelar', style: TextStyle(color: AppColors.light.primary)),
          ),
        ],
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
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Limpar', style: TextStyle(color: AppColors.light.primary)),
                    onPressed: () => Navigator.of(context).pop(null),
                  ),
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

/// Pequeno Widget radio custom com look Cupertino
class CupertinoRadioChoice<T> extends StatelessWidget {
  final T value;
  final T groupValue;
  final ValueChanged<T> onChanged;
  const CupertinoRadioChoice({
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.light.primary : CupertinoColors.systemGrey,
            width: 2,
          ),
          color: selected ? AppColors.light.primary : CupertinoColors.white,
        ),
      ),
    );
  }
}
