import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/questao_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/services/questao_service.dart';

/// Formulário para criar uma nova questão.
///
/// Pode ser usada de duas formas:
/// 1. Em "Questões": salva direto no banco e atualiza a lista
/// 2. Em "Provas": salva no banco e retorna a questão criada
///
/// Parâmetros:
/// - [disciplina]: Disciplina pré-selecionada (opcional)
/// - [onSuccess]: Callback chamado após criar questão com sucesso (opcional)
class CriarQuestaoPage extends ConsumerStatefulWidget {
  /// Disciplina pré-selecionada (opcional).
  /// Se null, exibe selector para escolher disciplina.
  final Disciplina? disciplina;

  /// Callback chamado após criar questão com sucesso.
  /// Recebe a questão criada como parâmetro.
  final void Function(Questao)? onSuccess;

  const CriarQuestaoPage({
    super.key,
    this.disciplina,
    this.onSuccess,
  });

  @override
  ConsumerState<CriarQuestaoPage> createState() => _CriarQuestaoPageState();
}

class _CriarQuestaoPageState extends ConsumerState<CriarQuestaoPage> {
  final _tituloController = TextEditingController();
  final _enunciadoController = TextEditingController();
  final _numeroLinhasController = TextEditingController();

  TipoQuestao _tipoQuestao = TipoQuestao.multiplaEscolha;
  NivelPeso _nivelPeso = NivelPeso.baixo;
  bool _isLoading = false;

  // Alternativas para MCQ
  final List<TextEditingController> _alternativaControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  int? _alternativaCorretaIndex = 0;

  // Mock para upload de foto
  String? _selectedImagePath;

  /// Disciplina selecionada (pode ser inicializada via widget ou selecionada pelo usuário)
  Disciplina? _selectedDisciplina;

  @override
  void initState() {
    super.initState();
    _selectedDisciplina = widget.disciplina;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _enunciadoController.dispose();
    _numeroLinhasController.dispose();
    for (final controller in _alternativaControllers) {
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
    _showMessage('Upload de fotos será implementado em breve');
    setState(() {
      _selectedImagePath = 'mock_image_path.jpg';
    });
  }

  Future<void> _criarQuestao() async {
    final titulo = _tituloController.text.trim();
    final enunciado = _enunciadoController.text.trim();

    if (titulo.isEmpty || enunciado.isEmpty) {
      _showMessage('Preencha o título e o enunciado');
      return;
    }

    if (_selectedDisciplina == null) {
      _showMessage('Por favor, selecione uma disciplina');
      return;
    }

    // Validar alternativas para MCQ
    List<Map<String, dynamic>>? alternativas;
    if (_tipoQuestao == TipoQuestao.multiplaEscolha) {
      final textos = _alternativaControllers
          .map((controller) => controller.text.trim())
          .toList();

      if (textos.any((texto) => texto.isEmpty)) {
        _showMessage('Preencha todas as 5 alternativas');
        return;
      }

      if (_alternativaCorretaIndex == null) {
        _showMessage('Selecione a alternativa correta');
        return;
      }

      alternativas = List.generate(5, (index) {
        return {
          'texto': textos[index],
          'correta': index == _alternativaCorretaIndex,
          'ordem': index + 1,
        };
      });
    }

    // Validar número de linhas para dissertativa
    int? numeroLinhas;
    if (_tipoQuestao == TipoQuestao.dissertativa) {
      final numeroLinhasText = _numeroLinhasController.text.trim();
      if (numeroLinhasText.isEmpty) {
        _showMessage('Preencha o número de linhas para questões dissertativas');
        return;
      }
      numeroLinhas = int.tryParse(numeroLinhasText);
      if (numeroLinhas == null || numeroLinhas <= 0) {
        _showMessage('Número de linhas deve ser maior que 0');
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final service = ref.read(questaoServiceProvider);
      final questao = await service.createQuestao(
        titulo: titulo,
        enunciado: enunciado,
        disciplinaId: _selectedDisciplina!.id,
        tipoQuestao: _tipoQuestao,
        nivelPeso: _nivelPeso,
        numeroLinhas: numeroLinhas,
        alternativas: alternativas,
      );

      if (mounted) {
        // Se forneceu callback onSuccess, chama ele
        if (widget.onSuccess != null) {
          widget.onSuccess!(questao);
        }

        // Sempre retorna a questão via Navigator.pop
        // IMPORTANTE: Usar rootNavigator: false para corresponder ao push
        Navigator.of(context, rootNavigator: false).pop(questao);
      }
    } on QuestaoException catch (e) {
      if (mounted) {
        _showMessage(e.message);
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Erro inesperado ao criar questão');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Sucesso'),
        content: const Text('Questão criada com sucesso!'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showDisciplinaActionSheet(List<Disciplina> disciplinas) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: const Text('Selecionar Disciplina'),
        actions: disciplinas.map((disciplina) {
          return CupertinoActionSheetAction(
            onPressed: () {
              setState(() {
                _selectedDisciplina = disciplina;
              });
              Navigator.pop(context);
            },
            child: Text(disciplina.nome),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Widget _buildDisciplinaSelector() {
    final colors = ref.colors;
    final disciplinasAsync = ref.watch(disciplinasProvider);

    return disciplinasAsync.when(
      loading: () => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.border.withValues(alpha: 0.3),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CupertinoActivityIndicator(),
            SizedBox(width: 12),
            Text('Carregando disciplinas...'),
          ],
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.error.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          'Erro ao carregar disciplinas',
          style: TextStyle(color: colors.error),
        ),
      ),
      data: (disciplinas) {
        if (disciplinas.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              'Nenhuma disciplina disponível',
              style: TextStyle(color: colors.muted),
            ),
          );
        }

        return CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _isLoading ? null : () => _showDisciplinaActionSheet(disciplinas),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDisciplina?.nome ?? 'Selecione uma disciplina',
                  style: TextStyle(
                    color: _selectedDisciplina != null
                        ? colors.text
                        : colors.muted,
                    fontSize: 15,
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_down,
                  color: colors.muted,
                  size: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Nova Questão',
      showBackButton: true,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Disciplina
          if (widget.disciplina == null) ...[
            _buildSectionLabel('Disciplina'),
            const SizedBox(height: 8),
            _buildDisciplinaSelector(),
            const SizedBox(height: 20),
          ],

          // Se disciplina foi fornecida, mostra read-only
          if (widget.disciplina != null) ...[
            _buildSectionLabel('Disciplina'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                widget.disciplina!.nome,
                style: TextStyle(
                  color: colors.muted,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Título
          _buildSectionLabel('Título'),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _tituloController,
            placeholder: 'Ex: Questão sobre algoritmos',
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.3),
              ),
            ),
            style: TextStyle(color: colors.text),
            placeholderStyle: TextStyle(color: colors.muted),
            enabled: !_isLoading,
          ),

          const SizedBox(height: 20),

          // Enunciado
          _buildSectionLabel('Enunciado'),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _enunciadoController,
            placeholder: 'Descreva a questão em detalhes...',
            maxLines: 5,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.3),
              ),
            ),
            style: TextStyle(color: colors.text),
            placeholderStyle: TextStyle(color: colors.muted),
            enabled: !_isLoading,
          ),

          const SizedBox(height: 20),

          // Tipo da Questão
          _buildSectionLabel('Tipo da Questão'),
          const SizedBox(height: 8),
          CupertinoSlidingSegmentedControl<TipoQuestao>(
            groupValue: _tipoQuestao,
            children: {
              TipoQuestao.multiplaEscolha: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Múltipla Escolha',
                  style: TextStyle(
                    fontSize: 15,
                    color: _tipoQuestao == TipoQuestao.multiplaEscolha
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              TipoQuestao.dissertativa: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Dissertativa',
                  style: TextStyle(
                    fontSize: 15,
                    color: _tipoQuestao == TipoQuestao.dissertativa
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
            },
            onValueChanged: (value) {
              if (value != null) {
                setState(() {
                  _tipoQuestao = value;
                  if (_tipoQuestao == TipoQuestao.multiplaEscolha) {
                    _alternativaCorretaIndex ??= 0;
                  } else {
                    _alternativaCorretaIndex = null;
                  }
                });
              }
            },
            thumbColor: colors.primary,
            backgroundColor: colors.surface,
          ),

          const SizedBox(height: 20),

          // Peso
          _buildSectionLabel('Peso'),
          const SizedBox(height: 8),
          CupertinoSlidingSegmentedControl<NivelPeso>(
            groupValue: _nivelPeso,
            children: {
              NivelPeso.baixo: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Baixo',
                  style: TextStyle(
                    fontSize: 15,
                    color: _nivelPeso == NivelPeso.baixo
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              NivelPeso.medio: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Médio',
                  style: TextStyle(
                    fontSize: 15,
                    color: _nivelPeso == NivelPeso.medio
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
              NivelPeso.alto: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Alto',
                  style: TextStyle(
                    fontSize: 15,
                    color: _nivelPeso == NivelPeso.alto
                        ? CupertinoColors.white
                        : colors.text,
                  ),
                ),
              ),
            },
            onValueChanged: (value) {
              if (value != null) {
                setState(() => _nivelPeso = value);
              }
            },
            thumbColor: colors.primary,
            backgroundColor: colors.surface,
          ),

          const SizedBox(height: 20),

          // Upload de Foto (opcional)
          _buildSectionLabel('Imagem (opcional)'),
          const SizedBox(height: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isLoading ? null : _handlePhotoUpload,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.5),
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

          // Alternativas (somente para MCQ)
          if (_tipoQuestao == TipoQuestao.multiplaEscolha) ...[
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
            for (var i = 0; i < _alternativaControllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _isLoading ? null : () => setState(() => _alternativaCorretaIndex = i),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _alternativaCorretaIndex == i
                                ? colors.primary
                                : CupertinoColors.systemGrey,
                            width: 2,
                          ),
                          color: _alternativaCorretaIndex == i
                              ? colors.primary
                              : CupertinoColors.white,
                        ),
                        child: _alternativaCorretaIndex == i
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
                        controller: _alternativaControllers[i],
                        placeholder:
                            'Alternativa ${String.fromCharCode(65 + i)}',
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: colors.border.withValues(alpha: 0.3),
                          ),
                        ),
                        style: TextStyle(color: colors.text),
                        placeholderStyle: TextStyle(color: colors.muted),
                        enabled: !_isLoading,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],

          // Número de linhas (somente para Dissertativa)
          if (_tipoQuestao == TipoQuestao.dissertativa) ...[
            _buildSectionLabel('Número de Linhas'),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _numeroLinhasController,
              placeholder: 'Ex: 10',
              keyboardType: TextInputType.number,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.3),
                ),
              ),
              style: TextStyle(color: colors.text),
              placeholderStyle: TextStyle(color: colors.muted),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 24),

          // Botão Criar Questão
          CupertinoButton.filled(
            onPressed: _isLoading ? null : _criarQuestao,
            child: _isLoading
                ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                : const Text(
                    'Criar Questão',
                    style: TextStyle(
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
