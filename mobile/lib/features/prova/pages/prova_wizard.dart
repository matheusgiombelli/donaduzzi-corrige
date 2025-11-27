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
import 'package:donaduzzi_corrige/features/prova/services/prova_service.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';

/// Wizard para criar uma prova (processo de 2 etapas).
///
/// Permite configurar informações da prova e selecionar questões.
class ProvaWizardPage extends ConsumerStatefulWidget {
  const ProvaWizardPage({super.key});

  @override
  ConsumerState<ProvaWizardPage> createState() => _ProvaWizardPageState();
}

class _ProvaWizardPageState extends ConsumerState<ProvaWizardPage> {
  int _step = 0;
  bool _isSaving = false;

  // Controllers / valores do formulário (step 0)
  Disciplina? _selectedDisciplina;
  Turma? _selectedTurma;
  DateTime _selectedDate = DateTime.now();
  int _numeroVariacoes = 1;

  // Step 1: lista de questões selecionadas
  final List<Questao> _selectedQuestions = [];

  // Validação simples do step 0
  bool get _step1Valid =>
      _selectedDisciplina != null &&
      _selectedTurma != null;

  void _next() {
    if (_step == 0 && !_step1Valid) {
      String mensagem = 'Preencha todos os campos corretamente:\n';
      if (_selectedDisciplina == null) mensagem += '- Disciplina\n';
      if (_selectedTurma == null) mensagem += '- Turma\n';
      _showMessage(mensagem);
      return;
    }
    if (_step == 1 && _selectedQuestions.isEmpty) {
      _showMessage('Adicione pelo menos uma questão à prova.');
      return;
    }
    if (_step < 1) setState(() => _step++);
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
    // IMPORTANTE: Usar rootNavigator: false para manter no contexto correto
    final questao = await Navigator.of(context, rootNavigator: false).push<Questao>(
      CupertinoPageRoute(
        builder: (_) => CriarQuestaoPage(
          disciplina: _selectedDisciplina,
        ),
      ),
    );

    if (questao != null) {
      // Verificar se questão já existe na lista (por ID)
      if (_selectedQuestions.any((q) => q.id == questao.id)) {
        _showMessage('Esta questão já foi adicionada à prova.');
        return;
      }

      setState(() {
        _selectedQuestions.add(questao);
      });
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
      // Filtrar questões que já existem na lista
      final questoesNovas = questions.where((q) {
        return !_selectedQuestions.any((existing) => existing.id == q.id);
      }).toList();

      if (questoesNovas.isEmpty) {
        _showMessage('Todas as questões selecionadas já estão na prova.');
        return;
      }

      // Avisar se algumas questões foram ignoradas
      if (questoesNovas.length < questions.length) {
        final ignoradas = questions.length - questoesNovas.length;
        _showMessage(
          '$ignoradas questão${ignoradas > 1 ? 'ões' : ''} já estava${ignoradas > 1 ? 'm' : ''} '
          'na prova e foi${ignoradas > 1 ? 'ram' : ''} ignorada${ignoradas > 1 ? 's' : ''}.',
        );
      }

      setState(() => _selectedQuestions.addAll(questoesNovas));
    }
  }

  /// Salva a prova e retorna para a tela principal.
  Future<void> _saveProva() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final service = ref.read(provaServiceProvider);

      // Montar dados da prova
      final questoes = _selectedQuestions.asMap().entries.map((entry) {
        final index = entry.key;
        final questao = entry.value;

        return QuestaoProvaCreate(
          questaoId: questao.id,
          ordemQuestao: index + 1, // Ordem começando de 1
        );
      }).toList();

      final provaCreate = ProvaCreate(
        dataAplicacao: _selectedDate,
        turmaId: _selectedTurma!.id,
        questoes: questoes,
        numeroVariacoes: _numeroVariacoes,
      );

      // Criar prova no backend
      await service.criarProva(provaCreate);

      // Invalidar lista de provas para forçar atualização
      ref.invalidate(provasProvider);

      if (mounted) {
        final mensagemVariacoes = _numeroVariacoes > 1
            ? ' com $_numeroVariacoes variações'
            : '';
        _showSuccessMessage(
          'Prova criada com sucesso$mensagemVariacoes!\n'
          '${_selectedQuestions.length} questão${_selectedQuestions.length != 1 ? 'ões' : ''} incluída${_selectedQuestions.length != 1 ? 's' : ''}.',
        );

        // Aguarda um momento para mostrar a mensagem
        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          // Fecha o diálogo de sucesso (usa rootNavigator porque está dentro de tab)
          Navigator.of(context, rootNavigator: true).pop();
          // Aguarda um pouco e fecha a página do wizard
          await Future.delayed(const Duration(milliseconds: 100));
          if (mounted) {
            Navigator.of(context).pop();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showErrorMessage('Erro ao criar prova: ${e.toString()}');
      }
    }
  }

  void _showSuccessMessage(String text) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              CupertinoIcons.checkmark_circle_fill,
              color: CupertinoColors.systemGreen,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }

  void _showErrorMessage(String text) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Erro'),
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

  /// Calcula valores brutos em tempo real com base nas questões selecionadas.
  Map<String, double> _calcularValoresBrutos() {
    if (_selectedQuestions.isEmpty) {
      return {
        'totalBruto': 0.0,
        'fatorNormalizacao': 0.0,
      };
    }

    double totalBruto = 0.0;

    // Constantes de cálculo (replicando a lógica do backend)
    const pesoBase = {
      'dissertativa': 1.0,
      'multipla_escolha': 0.5,
    };

    const multiplicadores = {
      'baixo': 0.8,
      'medio': 1.0,
      'alto': 1.4,
    };

    for (final questao in _selectedQuestions) {
      final tipo = questao.tipoQuestao == TipoQuestao.dissertativa
          ? 'dissertativa'
          : 'multipla_escolha';
      final nivel = questao.nivelPeso.value; // 'baixo', 'medio' ou 'alto'

      final peso = pesoBase[tipo]!;
      final multiplicador = multiplicadores[nivel]!;
      final valorBruto = peso * multiplicador;

      totalBruto += valorBruto;
    }

    final fatorNormalizacao = totalBruto > 0 ? 10.0 / totalBruto : 0.0;

    return {
      'totalBruto': totalBruto,
      'fatorNormalizacao': fatorNormalizacao,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final steps = ['Informações', 'Selecionar Questões'];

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
                    onPressed: _isSaving ? null : (_step == 1 ? _saveProva : _next),
                    child: _isSaving
                        ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                        : Text(
                            _step == 1 ? 'Salvar' : 'Próximo',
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

              const SizedBox(height: 16),
              // Informação sobre o valor da prova
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsRegular.info,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Todas as provas sempre valem 10 pontos. O valor de cada questão é calculado automaticamente com base no tipo e nível de dificuldade.',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.text.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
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

              const SizedBox(height: 16),
              Text(
                'Número de Variações',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Crie diferentes versões da prova com questões e alternativas embaralhadas',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 8),

              // Picker de número de variações
              CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 14),
                color: colors.surface,
                onPressed: () {
                  showCupertinoModalPopup<void>(
                    context: context,
                    builder: (modalContext) {
                      final tempNum = [_numeroVariacoes];
                      return Container(
                        height: 250,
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
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: const Text('Cancelar'),
                                      onPressed: () => Navigator.of(modalContext).pop(),
                                    ),
                                    CupertinoButton(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: const Text('OK'),
                                      onPressed: () {
                                        setState(() => _numeroVariacoes = tempNum[0]);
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
                              // Picker
                              Expanded(
                                child: CupertinoPicker(
                                  scrollController: FixedExtentScrollController(
                                    initialItem: _numeroVariacoes - 1,
                                  ),
                                  itemExtent: 40,
                                  onSelectedItemChanged: (int index) {
                                    tempNum[0] = index + 1;
                                  },
                                  children: List.generate(10, (index) {
                                    final num = index + 1;
                                    return Center(
                                      child: Text(
                                        num == 1 ? '$num variação' : '$num variações',
                                        style: TextStyle(fontSize: 18, color: colors.text),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _numeroVariacoes == 1
                          ? '1 variação (sem embaralhamento)'
                          : '$_numeroVariacoes variações',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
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

    // Calcular valores brutos em tempo real
    final calculo = _calcularValoresBrutos();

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

          // Cálculo em tempo real
          if (_selectedQuestions.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Bruto:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        (calculo['totalBruto'] ?? 0.0).toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Fator Normalização:',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.text.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        '${(calculo['fatorNormalizacao'] ?? 0.0).toStringAsFixed(4)}x',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.text.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nota Final:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        '10.00 pontos',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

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

}
