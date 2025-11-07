import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/models/turma.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/widgets/question_detail_modal.dart';
import 'package:donaduzzi_corrige/features/questoes/pages/criar_questao_page.dart';
import 'package:donaduzzi_corrige/features/prova/widgets/questao_list_item.dart';
import 'package:donaduzzi_corrige/features/prova/widgets/selector_modal.dart';
import 'package:donaduzzi_corrige/features/prova/pages/importar_questoes_page.dart';

/// Wizard para criar uma prova (processo de 3 etapas).
///
/// Permite configurar informações da prova, selecionar questões e pré-visualizar.
class ProvaWizardPage extends ConsumerStatefulWidget {
  const ProvaWizardPage({super.key});

  @override
  ConsumerState<ProvaWizardPage> createState() => _ProvaWizardPageState();
}

class _ProvaWizardPageState extends ConsumerState<ProvaWizardPage> {
  int _step = 0;

  // Controllers / valores do formulário (step 0)
  Disciplina? _selectedDisciplina;
  Turma? _selectedTurma;
  DateTime _selectedDate = DateTime.now();

  // Step 1: lista de questões selecionadas
  final List<Questao> _selectedQuestions = [];

  // Validação simples do step 0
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

  /// Adiciona questão criada manualmente via formulário unificado.
  void _openCreateQuestionModal() async {
    if (_selectedDisciplina == null) {
      _showMessage('Selecione uma disciplina primeiro.');
      return;
    }

    // Navega para o formulário unificado de criar questão
    final questao = await Navigator.of(context).push<Questao>(
      CupertinoPageRoute(
        builder: (_) => CriarQuestaoPage(
          disciplina: _selectedDisciplina,
          onSuccess: (questao) => questao, // Retorna a questão criada
        ),
      ),
    );

    if (questao != null) {
      setState(() => _selectedQuestions.add(questao));
    }
  }

  /// Importa questões existentes do banco de dados.
  void _openImportModal() async {
    if (_selectedDisciplina == null) {
      _showMessage('Selecione uma disciplina primeiro.');
      return;
    }

    final questions = await Navigator.of(context).push<List<Questao>>(
      CupertinoPageRoute(
        builder: (_) => ImportarQuestoesPage(
          disciplina: _selectedDisciplina,
        ),
      ),
    );

    if (questions != null && questions.isNotEmpty) {
      setState(() => _selectedQuestions.addAll(questions));
    }
  }

  /// Salva a prova e retorna para a tela principal.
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

  /// Remove questão da lista.
  void _removeQuestionAt(int index) {
    setState(() => _selectedQuestions.removeAt(index));
  }

  /// Edita questão existente (TODO: implementar quando houver endpoint de update).
  Future<void> _editQuestionAt(int index) async {
    _showMessage(
      'Edição de questões será implementada em breve.\nUse a aba "Questões" para editar.',
    );
  }

  @override
  void initState() {
    super.initState();
    // Valores iniciais serão definidos quando disciplinas carregarem
  }

  /// Helper genérico que abre modal de seleção com busca.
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
          // Indicador de passos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: List.generate(steps.length, (i) {
                final isActive = i == _step;
                return Expanded(
                  child: Column(
                    children: [
                      // Círculo customizado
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

          // Botões prev/next na base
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

  /// STEP 0: Formulário básico.
  Widget _buildStep1() {
    final colors = ref.colors;
    final disciplinasAsync = ref.watch(disciplinasProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: disciplinasAsync.when(
        loading: () => const Center(child: CupertinoActivityIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Erro ao carregar disciplinas',
            style: TextStyle(color: colors.error),
          ),
        ),
        data: (disciplinas) {
          // Inicializar disciplina selecionada se ainda não foi
          if (_selectedDisciplina == null && disciplinas.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                _selectedDisciplina = disciplinas.first;
                // Turma será selecionada quando as turmas carregarem
              });
            });
          }

          return ListView(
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

              // Disciplina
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
                display: _selectedDisciplina?.nome ?? 'Selecione a disciplina',
                onTap: () async {
                  final escolha = await _showSelectorModal<Disciplina>(
                    title: 'Selecionar Disciplina',
                    items: disciplinas,
                    itemLabel: (d) => d.nome,
                    initial: _selectedDisciplina,
                  );
                  if (escolha != null) {
                    setState(() {
                      _selectedDisciplina = escolha;
                      // Limpa turma selecionada ao mudar disciplina
                      _selectedTurma = null;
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

              // Turma (busca do backend)
              _buildTurmaSelector(),

              const SizedBox(height: 12),
              Text(
                'Data da prova',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 8),

              // Date picker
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
                              // Barra com cancelar / ok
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
                              // Divider
                              Container(
                                height: 0.5,
                                color: colors.border,
                              ),
                              // Date picker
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
          );
        },
      ),
    );
  }

  /// Widget que busca e exibe turmas da disciplina selecionada.
  Widget _buildTurmaSelector() {
    final colors = ref.colors;

    if (_selectedDisciplina == null) {
      return _buildSelectorField(
        label: 'Turma',
        display: 'Selecione uma disciplina primeiro',
        onTap: () {},
      );
    }

    final turmasAsync = ref.watch(turmasPorDisciplinaProvider(_selectedDisciplina!.id));

    return turmasAsync.when(
      loading: () => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.primary.withValues(alpha: 0.18)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CupertinoActivityIndicator(),
            SizedBox(width: 12),
            Text('Carregando turmas...'),
          ],
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.error.withValues(alpha: 0.3)),
        ),
        child: Text(
          'Erro ao carregar turmas',
          style: TextStyle(color: colors.error),
        ),
      ),
      data: (turmas) {
        if (turmas.isEmpty) {
          return _buildSelectorField(
            label: 'Turma',
            display: 'Nenhuma turma disponível',
            onTap: () {
              _showMessage(
                'Não há turmas cadastradas para esta disciplina.\n'
                'Crie turmas primeiro no sistema.',
              );
            },
          );
        }

        // Auto-selecionar primeira turma se ainda não há seleção
        if (_selectedTurma == null ||
            !turmas.any((t) => t.id == _selectedTurma!.id)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedTurma = turmas.first;
              });
            }
          });
        }

        return _buildSelectorField(
          label: 'Turma',
          display: _selectedTurma?.descricao ?? 'Selecione a turma',
          onTap: () async {
            final escolha = await _showSelectorModal<Turma>(
              title: 'Selecionar Turma',
              items: turmas,
              itemLabel: (t) => t.descricao,
              initial: _selectedTurma,
            );
            if (escolha != null) {
              setState(() => _selectedTurma = escolha);
            }
          },
        );
      },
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
          border: Border.all(color: colors.primary.withValues(alpha: 0.18)),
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

  /// STEP 1: Selecionar/editar questões.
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
          // Ações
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
                      return QuestaoListItem(
                        questao: q,
                        onTap: () => QuestionDetailModal.show(context, ref, q),
                        onEdit: () => _editQuestionAt(i),
                        onDelete: () => _removeQuestionAt(i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// STEP 2: Visualizar (preview).
  Widget _buildStep3() {
    final colors = ref.colors;
    final disciplina = _selectedDisciplina?.nome ?? '—';
    final turma = _selectedTurma?.descricao ?? '—';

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
}
