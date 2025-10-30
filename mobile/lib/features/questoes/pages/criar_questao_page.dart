import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/questao_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/services/questao_service.dart';

/// Formulário para criar uma nova questão.
class CriarQuestaoPage extends ConsumerStatefulWidget {
  final Disciplina disciplina;

  const CriarQuestaoPage({
    super.key,
    required this.disciplina,
  });

  @override
  ConsumerState<CriarQuestaoPage> createState() => _CriarQuestaoPageState();
}

class _CriarQuestaoPageState extends ConsumerState<CriarQuestaoPage> {
  final _tituloController = TextEditingController();
  final _enunciadoController = TextEditingController();

  TipoQuestao _tipoQuestao = TipoQuestao.multiplaEscolha;
  NivelPeso _nivelPeso = NivelPeso.baixo;
  bool _isLoading = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _enunciadoController.dispose();
    super.dispose();
  }

  Future<void> _criarQuestao() async {
    final titulo = _tituloController.text.trim();
    final enunciado = _enunciadoController.text.trim();

    if (titulo.isEmpty) {
      _showErrorDialog('Por favor, preencha o título da questão');
      return;
    }

    if (enunciado.isEmpty) {
      _showErrorDialog('Por favor, preencha o enunciado da questão');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final service = ref.read(questaoServiceProvider);
      await service.createQuestao(
        titulo: titulo,
        enunciado: enunciado,
        disciplinaId: widget.disciplina.id,
        tipoQuestao: _tipoQuestao,
        nivelPeso: _nivelPeso,
      );

      if (mounted) {
        _showSuccessDialog();
      }
    } on QuestaoException catch (e) {
      if (mounted) {
        _showErrorDialog(e.message);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Erro inesperado ao criar questão');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Erro'),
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
                Navigator.of(context).pop(true); // Retorna true = sucesso
              }
            },
          ),
        ],
      ),
    );
  }

  void _showTipoQuestaoActionSheet() {
    final colors = ref.colors;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: const Text('Tipo de Questão'),
        actions: TipoQuestao.values.map((tipo) {
          final label = tipo == TipoQuestao.multiplaEscolha
              ? 'Múltipla Escolha'
              : 'Dissertativa';

          return CupertinoActionSheetAction(
            onPressed: () {
              setState(() {
                _tipoQuestao = tipo;
              });
              Navigator.pop(context);
            },
            child: Text(label),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _showNivelPesoActionSheet() {
    final colors = ref.colors;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: const Text('Nível de Peso'),
        actions: NivelPeso.values.map((peso) {
          final label = peso == NivelPeso.baixo
              ? 'Baixo'
              : peso == NivelPeso.medio
                  ? 'Médio'
                  : 'Alto';

          return CupertinoActionSheetAction(
            onPressed: () {
              setState(() {
                _nivelPeso = peso;
              });
              Navigator.pop(context);
            },
            child: Text(label),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancelar'),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Nova Questão',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          // Disciplina (read-only)
          Text(
            'Disciplina',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.border.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              widget.disciplina.nome,
              style: TextStyle(
                color: colors.muted,
                fontSize: 15,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Título
          Text(
            'Título',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _tituloController,
            placeholder: 'Ex: Questão sobre derivadas',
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

          const SizedBox(height: 20),

          // Enunciado
          Text(
            'Enunciado',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _enunciadoController,
            placeholder: 'Digite o enunciado da questão...',
            padding: const EdgeInsets.all(14),
            maxLines: 5,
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

          const SizedBox(height: 20),

          // Tipo de Questão
          Text(
            'Tipo de Questão',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isLoading ? null : _showTipoQuestaoActionSheet,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tipoQuestao == TipoQuestao.multiplaEscolha
                        ? 'Múltipla Escolha'
                        : 'Dissertativa',
                    style: TextStyle(
                      color: colors.text,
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
          ),

          const SizedBox(height: 20),

          // Nível de Peso
          Text(
            'Nível de Peso',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _isLoading ? null : _showNivelPesoActionSheet,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.border.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _nivelPeso == NivelPeso.baixo
                        ? 'Baixo'
                        : _nivelPeso == NivelPeso.medio
                            ? 'Médio'
                            : 'Alto',
                    style: TextStyle(
                      color: colors.text,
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
          ),

          const SizedBox(height: 24),

          // Botão Criar
          CupertinoButton(
            color: colors.primary,
            onPressed: _isLoading ? null : _criarQuestao,
            child: _isLoading
                ? const CupertinoActivityIndicator(
                    color: CupertinoColors.white,
                  )
                : const Text(
                    'Criar Questão',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
