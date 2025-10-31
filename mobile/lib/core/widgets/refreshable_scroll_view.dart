import 'package:flutter/cupertino.dart';

/// Widget reutilizável que encapsula CustomScrollView com pull-to-refresh.
///
/// Fornece comportamento de "arrastar para baixo e soltar para recarregar"
/// usando CupertinoSliverRefreshControl (iOS-style).
///
/// Exemplo de uso:
/// ```dart
/// RefreshableScrollView(
///   onRefresh: () async {
///     ref.invalidate(myProvider);
///     await ref.read(myProvider.future);
///   },
///   slivers: [
///     SliverList(
///       delegate: SliverChildListDelegate([
///         // Seu conteúdo aqui
///       ]),
///     ),
///   ],
/// )
/// ```
class RefreshableScrollView extends StatelessWidget {
  /// Callback chamado quando o usuário arrasta para baixo e solta.
  /// Deve retornar um Future que completa quando o refresh terminar.
  final Future<void> Function() onRefresh;

  /// Lista de slivers a serem exibidos no scroll view.
  /// Estes slivers aparecem APÓS o refresh control.
  final List<Widget> slivers;

  /// Controller opcional para controlar programaticamente o scroll.
  final ScrollController? controller;

  /// Física do scroll. Padrão: AlwaysScrollableScrollPhysics.
  final ScrollPhysics? physics;

  const RefreshableScrollView({
    super.key,
    required this.onRefresh,
    required this.slivers,
    this.controller,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Pull-to-refresh control (iOS-style)
        CupertinoSliverRefreshControl(
          onRefresh: onRefresh,
        ),
        // Conteúdo fornecido pelo usuário
        ...slivers,
      ],
    );
  }
}
