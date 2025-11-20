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
import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/prova/widgets/questao_list_item.dart';
import 'package:donaduzzi_corrige/features/prova/pages/importar_questoes_page.dart';
import 'package:donaduzzi_corrige/features/prova/services/prova_service.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';

/// Página para editar uma prova existente.
///
/// Permite modificar informações da prova e suas questões.
/// Alterações afetam todas as variações do grupo.
class EditarProvaPage extends ConsumerStatefulWidget {
  final Prova prova;

  const EditarProvaPage({
    required this.prova,
    super.key,
  });

  @override
  ConsumerState<EditarProvaPage> createState() => _EditarProvaPageState();
}

class _EditarProvaPageState extends ConsumerState<EditarProvaPage> {
  int _step = 0;
  bool _isSaving = false;

  // Controllers / valores do formulário (step 0)
  Disciplina? _selectedDisciplina;
  Turma? _selectedTurma;
  late DateTime _selectedDate;
  late TextEditingController _valorTotalController;
  late TextEditingController _pesoMultiplaEscolhaController;
  late TextEditingController _pesoDissertativaController;

  // Step 1: lista de questões selecionadas
  final List<Questao> _selectedQuestions = [];

  @override
  void initState() {
    super.initState();

    // Pré-preencher com dados da prova existente
    _selectedDate = widget.prova.dataAplicacao;
    _valorTotalController = TextEditingController(
      text: widget.prova.valorTotal.toString(),
    );
    _pesoMultiplaEscolhaController = TextEditingController(
      text: widget.prova.pesoMultiplaEscolha.toString(),
    );
    _pesoDissertativaController = TextEditingController(
      text: widget.prova.pesoDissertativa.toString(),
    );

    // Carregar questões existentes
    _selectedQuestions.addAll(
      widget.prova.questoes.map((qp) => qp.questao).toList(),
    );

    // Carregar disciplina e turma serão feitos no build
  }

  // Validação simples do step 0
  bool get _step1Valid =>
      _selectedDisciplina != null &&
      _selectedTurma != null &&
      _isValidValorTotal() &&
      _isValidPesos();

  bool _isValidValorTotal() {
    final valor = double.tryParse(_valorTotalController.text);
    return valor != null && valor > 0;
  }

  bool _isValidPesos() {
    final pesoME = double.tryParse(_pesoMultiplaEscolhaController.text);
    final pesoDiss = double.tryParse(_pesoDissertativaController.text);

    if (pesoME == null || pesoDiss == null) return false;
    if (pesoME < 0 || pesoME > 1) return false;
    if (pesoDiss < 0 || pesoDiss > 1) return false;

    // Soma deve ser 1.0 (com tolerância de 0.001)
    final soma = pesoME + pesoDiss;
    return (soma - 1.0).abs() < 0.001;
  }

  @override
  void dispose() {
    _valorTotalController.dispose();
    _pesoMultiplaEscolhaController.dispose();
    _pesoDissertativaController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step == 0 && !_step1Valid) {
      String mensagem = 'Preencha todos os campos corretamente:\n';
      if (_selectedDisciplina == null) mensagem += '- Disciplina\n';
      if (_selectedTurma == null) mensagem += '- Turma\n';
      if (!_isValidValorTotal()) mensagem += '- Valor total inválido\n';
      if (!_isValidPesos()) {
        final pesoME = double.tryParse(_pesoMultiplaEscolhaController.text) ?? 0;
        final pesoDiss = double.tryParse(_pesoDissertativaController.text) ?? 0;
        final soma = pesoME + pesoDiss;
        mensagem += '- Soma dos pesos deve ser 1.0 (atual: ${soma.toStringAsFixed(2)})\n';
      }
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

  /// Atualiza a prova (e todas as variações).
  Future<void> _updateProva() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final service = ref.read(provaServiceProvider);

      // Criar DTO de atualização
      final provaUpdate = ProvaUpdate(
        valorTotal: double.parse(_valorTotalController.text),
        pesoMultiplaEscolha: double.parse(_pesoMultiplaEscolhaController.text),
        pesoDissertativa: double.parse(_pesoDissertativaController.text),
        dataAplicacao: _selectedDate,
      );

      // Atualizar prova no backend
      await service.atualizarProva(widget.prova.id, provaUpdate);

      // Invalidar lista de provas para forçar atualização
      ref.invalidate(provasProvider);

      if (mounted) {
        final mensagemVariacoes = widget.prova.temVariacoes
            ? '\nTodas as ${widget.prova.totalVariacoes} variações foram atualizadas!'
            : '';
        _showSuccessMessage(
          'Prova atualizada com sucesso!$mensagemVariacoes',
        );

        // Aguarda um momento para mostrar a mensagem
        await Future.delayed(const Duration(milliseconds: 1200));

        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showErrorMessage('Erro ao atualizar prova: ${e.toString()}');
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

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Editar Prova',
      child: Column(
        children: [
          // Barra de progresso
          Container(
            height: 50,
            color: colors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _StepIndicator(
                  label: 'Informações',
                  active: _step == 0,
                  completed: _step > 0,
                  colors: colors,
                ),
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: _step > 0 ? colors.primary : colors.border,
                  ),
                ),
                _StepIndicator(
                  label: 'Questões',
                  active: _step == 1,
                  completed: false,
                  colors: colors,
                ),
              ],
            ),
          ),

          // Conteúdo do step
          Expanded(
            child: _step == 0
                ? _buildStep1()
                : _buildStep2(),
          ),

          // Botões de navegação
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(
                top: BorderSide(color: colors.border, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                if (_step > 0)
                  Expanded(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      color: colors.border,
                      onPressed: _isSaving ? null : _prev,
                      child: Text(
                        'Voltar',
                        style: TextStyle(
                          color: colors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (_step > 0) const SizedBox(width: 12),
                Expanded(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    color: colors.primary,
                    onPressed: _isSaving
                        ? null
                        : (_step < 1 ? _next : _updateProva),
                    child: _isSaving
                        ? const CupertinoActivityIndicator(
                            color: CupertinoColors.white,
                          )
                        : Text(
                            _step < 1 ? 'Próximo' : 'Salvar Alterações',
                            style: const TextStyle(
                              color: CupertinoColors.white,
                              fontWeight: FontWeight.w600,
                            ),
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

  /// Step 0: Informações básicas da prova.
  Widget _buildStep1() {
    final colors = ref.colors;
    final disciplinasAsync = ref.watch(disciplinasProvider);
    final turmasAsync = ref.watch(turmasProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Disciplina
        Text(
          'Disciplina',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        disciplinasAsync.when(
          data: (disciplinas) {
            // Pré-selecionar disciplina
            if (_selectedDisciplina == null && disciplinas.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _selectedDisciplina = disciplinas.firstWhere(
                    (d) => d.nome == widget.prova.disciplinaNome,
                    orElse: () => disciplinas.first,
                  );
                });
              });
            }

            return CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showDisciplinaSelector(disciplinas),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedDisciplina?.nome ?? 'Selecione...',
                      style: TextStyle(
                        color: _selectedDisciplina != null
                            ? colors.text
                            : colors.muted,
                      ),
                    ),
                    Icon(
                      PhosphorIconsRegular.caretDown,
                      color: colors.muted,
                      size: 18,
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const CupertinoActivityIndicator(),
          error: (_, __) => Text(
            'Erro ao carregar disciplinas',
            style: TextStyle(color: colors.error),
          ),
        ),

        const SizedBox(height: 20),

        // Turma
        Text(
          'Turma',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        turmasAsync.when(
          data: (turmas) {
            // Pré-selecionar turma
            if (_selectedTurma == null && turmas.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _selectedTurma = turmas.firstWhere(
                    (t) => t.descricao == widget.prova.turmaNome,
                    orElse: () => turmas.first,
                  );
                });
              });
            }

            // Filtrar turmas pela disciplina selecionada
            final turmasFiltradas = _selectedDisciplina != null
                ? turmas
                    .where((t) => t.disciplinaId == _selectedDisciplina!.id)
                    .toList()
                : turmas;

            return CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showTurmaSelector(turmasFiltradas),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedTurma?.descricao ?? 'Selecione...',
                      style: TextStyle(
                        color: _selectedTurma != null
                            ? colors.text
                            : colors.muted,
                      ),
                    ),
                    Icon(
                      PhosphorIconsRegular.caretDown,
                      color: colors.muted,
                      size: 18,
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const CupertinoActivityIndicator(),
          error: (_, __) => Text(
            'Erro ao carregar turmas',
            style: TextStyle(color: colors.error),
          ),
        ),

        const SizedBox(height: 20),

        // Data de Aplicação
        Text(
          'Data de Aplicação',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _showDatePicker(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_selectedDate.day.toString().padLeft(2, '0')}/'
                  '${_selectedDate.month.toString().padLeft(2, '0')}/'
                  '${_selectedDate.year}',
                  style: TextStyle(color: colors.text),
                ),
                Icon(
                  PhosphorIconsRegular.calendar,
                  color: colors.muted,
                  size: 18,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Valor Total
        Text(
          'Valor Total (pontos)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        CupertinoTextField(
          controller: _valorTotalController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          placeholder: 'Ex: 10.0',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          style: TextStyle(color: colors.text),
          placeholderStyle: TextStyle(color: colors.muted),
        ),

        const SizedBox(height: 20),

        // Peso Múltipla Escolha
        Text(
          'Peso Múltipla Escolha (0.0 - 1.0)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        CupertinoTextField(
          controller: _pesoMultiplaEscolhaController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          placeholder: 'Ex: 0.4',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          style: TextStyle(color: colors.text),
          placeholderStyle: TextStyle(color: colors.muted),
        ),

        const SizedBox(height: 20),

        // Peso Dissertativa
        Text(
          'Peso Dissertativa (0.0 - 1.0)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        CupertinoTextField(
          controller: _pesoDissertativaController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          placeholder: 'Ex: 0.6',
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          style: TextStyle(color: colors.text),
          placeholderStyle: TextStyle(color: colors.muted),
        ),

        const SizedBox(height: 12),

        // Info sobre soma dos pesos
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                PhosphorIconsRegular.info,
                color: colors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'A soma dos pesos deve ser igual a 1.0',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (widget.prova.temVariacoes) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CupertinoColors.systemYellow.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: CupertinoColors.systemYellow.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  color: CupertinoColors.systemYellow,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Esta prova possui ${widget.prova.totalVariacoes} variações. Todas serão atualizadas.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.systemYellow,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Step 1: Seleção de questões.
  Widget _buildStep2() {
    final colors = ref.colors;

    return Column(
      children: [
        // Header com contador e botões
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              bottom: BorderSide(color: colors.border, width: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Questões Selecionadas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_selectedQuestions.length}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      color: colors.primary,
                      onPressed: _openCreateQuestionModal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            PhosphorIconsRegular.plus,
                            color: CupertinoColors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Criar',
                            style: TextStyle(
                              color: CupertinoColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      color: colors.border,
                      onPressed: _openImportModal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            PhosphorIconsRegular.downloadSimple,
                            color: colors.text,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Importar',
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Lista de questões
        if (_selectedQuestions.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    PhosphorIconsRegular.listBullets,
                    size: 64,
                    color: colors.muted,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma questão selecionada',
                    style: TextStyle(
                      fontSize: 16,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use os botões acima para adicionar questões',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _selectedQuestions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final questao = _selectedQuestions[index];
                return QuestaoListItem(
                  questao: questao,
                  ordem: index + 1,
                  onTap: () => _showQuestionDetail(questao),
                  onRemove: () {
                    setState(() => _selectedQuestions.removeAt(index));
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  void _showDisciplinaSelector(List<Disciplina> disciplinas) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: ref.colors.background,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: ref.colors.primary),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Confirmar',
                      style: TextStyle(
                        color: ref.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 40,
                scrollController: FixedExtentScrollController(
                  initialItem: disciplinas.indexOf(_selectedDisciplina ?? disciplinas.first),
                ),
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedDisciplina = disciplinas[index];
                    _selectedTurma = null; // Reset turma quando muda disciplina
                  });
                },
                children: disciplinas
                    .map((d) => Center(child: Text(d.nome)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTurmaSelector(List<Turma> turmas) {
    if (turmas.isEmpty) {
      _showMessage('Nenhuma turma disponível para esta disciplina.');
      return;
    }

    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: ref.colors.background,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: ref.colors.primary),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Confirmar',
                      style: TextStyle(
                        color: ref.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 40,
                scrollController: FixedExtentScrollController(
                  initialItem: turmas.indexOf(_selectedTurma ?? turmas.first),
                ),
                onSelectedItemChanged: (index) {
                  setState(() => _selectedTurma = turmas[index]);
                },
                children: turmas
                    .map((t) => Center(child: Text(t.descricao)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: ref.colors.background,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Cancelar',
                      style: TextStyle(color: ref.colors.primary),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: Text(
                      'Confirmar',
                      style: TextStyle(
                        color: ref.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: _selectedDate,
                onDateTimeChanged: (date) {
                  setState(() => _selectedDate = date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuestionDetail(Questao questao) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => QuestionDetailModal(questao: questao),
    );
  }
}

/// Indicador visual de step no wizard.
class _StepIndicator extends StatelessWidget {
  final String label;
  final bool active;
  final bool completed;
  final dynamic colors;

  const _StepIndicator({
    required this.label,
    required this.active,
    required this.completed,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: active || completed ? colors.primary : colors.border,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: completed
                ? Icon(
                    CupertinoIcons.checkmark,
                    color: CupertinoColors.white,
                    size: 16,
                  )
                : Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: active ? CupertinoColors.white : colors.muted,
                      shape: BoxShape.circle,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            color: active || completed ? colors.text : colors.muted,
          ),
        ),
      ],
    );
  }
}
