import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/disciplina_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/services/disciplina_service.dart';

/// Formulário para criar uma nova disciplina.
class CriarDisciplinaPage extends ConsumerStatefulWidget {
  const CriarDisciplinaPage({super.key});

  @override
  ConsumerState<CriarDisciplinaPage> createState() =>
      _CriarDisciplinaPageState();
}

class _CriarDisciplinaPageState extends ConsumerState<CriarDisciplinaPage> {
  final _nomeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _criarDisciplina() async {
    final nome = _nomeController.text.trim();

    if (nome.isEmpty) {
      _showErrorDialog('Por favor, preencha o nome da disciplina');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final service = ref.read(disciplinaServiceProvider);
      await service.createDisciplina(nome);

      if (mounted) {
        _showSuccessDialog();
      }
    } on DisciplinaException catch (e) {
      if (mounted) {
        _showErrorDialog(e.message);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Erro inesperado ao criar disciplina');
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
        content: const Text('Disciplina criada com sucesso!'),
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

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Nova Disciplina',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 16),
          Text(
            'Nome da Disciplina',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          CupertinoTextField(
            controller: _nomeController,
            placeholder: 'Ex: Cálculo I',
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
          const SizedBox(height: 24),
          CupertinoButton(
            color: colors.primary,
            onPressed: _isLoading ? null : _criarDisciplina,
            child: _isLoading
                ? const CupertinoActivityIndicator(
                    color: CupertinoColors.white,
                  )
                : const Text(
                    'Criar Disciplina',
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
