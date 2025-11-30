import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/home/providers/statistics_provider.dart';
import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';
import 'package:donaduzzi_corrige/features/prova/pages/editar_prova_page.dart';
import 'package:donaduzzi_corrige/features/prova/pages/prova_detalhes_page.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';
import 'package:donaduzzi_corrige/features/prova/services/prova_service.dart';

/// Widget de card reutilizável para exibir uma prova.
///
/// Suporta:
/// - Exibição de informações básicas da prova
/// - Expansão para mostrar variações (se existirem)
/// - Botões customizáveis de ação (editar, deletar, visualizar)
/// - Navegação para detalhes e edição
///
/// Exemplo de uso:
/// ```dart
/// ProvaCardWidget(
///   prova: minhaProva,
///   showEditButton: true,
///   showDeleteButton: true,
/// )
/// ```
class ProvaCardWidget extends ConsumerStatefulWidget {
  /// Prova a ser exibida no card.
  final Prova prova;

  /// Se deve mostrar botão de editar. Padrão: true.
  final bool showEditButton;

  /// Se deve mostrar botão de deletar. Padrão: true.
  final bool showDeleteButton;

  /// Callback customizado ao clicar no card.
  /// Se null, navega para EditarProvaPage (se showEditButton = true).
  final VoidCallback? onTap;

  /// Callback customizado após deletar com sucesso.
  final VoidCallback? onDeleteSuccess;

  const ProvaCardWidget({
    super.key,
    required this.prova,
    this.showEditButton = true,
    this.showDeleteButton = true,
    this.onTap,
    this.onDeleteSuccess,
  });

  @override
  ConsumerState<ProvaCardWidget> createState() => _ProvaCardWidgetState();
}

class _ProvaCardWidgetState extends ConsumerState<ProvaCardWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final prova = widget.prova;

    // Formatação de data
    final dataFormatada = prova.dataAplicacao != null
        ? '${prova.dataAplicacao!.day.toString().padLeft(2, '0')}/'
            '${prova.dataAplicacao!.month.toString().padLeft(2, '0')}/'
            '${prova.dataAplicacao!.year}'
        : 'Sem data';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.border.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card principal
          CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: widget.onTap ??
                (widget.showEditButton
                    ? () {
                        Navigator.of(context).push(
                          CupertinoPageRoute(
                            builder: (_) => EditarProvaPage(prova: prova),
                          ),
                        );
                      }
                    : null),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${prova.disciplinaNome} - ${prova.turmaNome}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                            // Badge de variações
                            if (prova.temVariacoes) ...[
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${prova.totalVariacoes} variações',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Botão expandir (se tem variações)
                      if (prova.temVariacoes)
                        CupertinoButton(
                          padding: const EdgeInsets.all(4),
                          minSize: 0,
                          onPressed: () {
                            setState(() => _isExpanded = !_isExpanded);
                          },
                          child: Icon(
                            _isExpanded
                                ? PhosphorIconsRegular.caretUp
                                : PhosphorIconsRegular.caretDown,
                            color: colors.primary,
                            size: 20,
                          ),
                        ),
                      // Botão de deletar
                      if (widget.showDeleteButton)
                        CupertinoButton(
                          padding: const EdgeInsets.all(4),
                          minSize: 0,
                          onPressed: () => _showDeleteDialog(context),
                          child: const Icon(
                            PhosphorIconsRegular.trash,
                            color: CupertinoColors.systemRed,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Data: $dataFormatada',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Valor Total: 10.00 pontos (normalizado)',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prova.questoes.length == 1
                        ? '1 questão'
                        : '${prova.questoes.length} questões',
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Lista de variações (se expandido)
          if (_isExpanded && prova.temVariacoes) _buildVariacoesList(colors),
        ],
      ),
    );
  }

  Widget _buildVariacoesList(colors) {
    // Buscar todas as variações do grupo usando o provider
    final variacoesAsync =
        ref.watch(variacoesGrupoProvider(widget.prova.grupoProvaId!));

    return variacoesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CupertinoActivityIndicator()),
      ),
      error: (_, __) => Container(),
      data: (variacoes) {
        // Ordenar por número de variação
        final variacoesOrdenadas = List<Prova>.from(variacoes)
          ..sort((a, b) => a.variacaoNumero.compareTo(b.variacaoNumero));

        return Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: colors.border.withOpacity(0.3),
              ),
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Variações:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: 8),
              ...variacoesOrdenadas.map((variacao) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            variacao.variacaoLabel,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Versão ${variacao.variacaoNumero}',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.text,
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.all(4),
                        minSize: 0,
                        onPressed: () {
                          Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (_) =>
                                  ProvaDetalhesPage(provaId: variacao.id),
                            ),
                          );
                        },
                        child: Icon(
                          PhosphorIconsRegular.eye,
                          color: colors.primary,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final colors = ref.colors;
    final prova = widget.prova;

    final mensagemVariacoes = prova.temVariacoes
        ? '\n\nAtenção: Todas as ${prova.totalVariacoes} variações serão deletadas!'
        : '';

    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Deletar Prova'),
        content: Text(
          'Tem certeza que deseja deletar esta prova? Esta ação não pode ser desfeita.$mensagemVariacoes',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Deletar'),
            onPressed: () async {
              Navigator.of(dialogContext).pop();

              try {
                final service = ref.read(provaServiceProvider);
                await service.deletarProva(prova.id);

                // Invalidar lista e estatísticas para atualizar
                ref.invalidate(provasProvider);
                ref.invalidate(provasPorMateriaProvider);

                // Callback customizado se fornecido
                widget.onDeleteSuccess?.call();

                if (context.mounted) {
                  showCupertinoDialog<void>(
                    context: context,
                    barrierDismissible: true,
                    builder: (ctx) => const CupertinoAlertDialog(
                      content: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            color: CupertinoColors.systemGreen,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text('Prova deletada com sucesso'),
                        ],
                      ),
                    ),
                  );

                  // Auto-fechar após 1.5s
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (context.mounted) {
                      Navigator.of(context, rootNavigator: true).pop();
                    }
                  });
                }
              } catch (e) {
                if (context.mounted) {
                  showCupertinoDialog<void>(
                    context: context,
                    builder: (ctx) => CupertinoAlertDialog(
                      title: const Text('Erro'),
                      content: Text('Erro ao deletar prova: ${e.toString()}'),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('OK'),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
