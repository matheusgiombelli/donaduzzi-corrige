import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';

class AppPageScaffold extends ConsumerWidget {
  final String title;
  final Widget child;
  final bool showBackButton;
  final List<Widget>? trailingActions;
  final Color? backgroundColor;

  const AppPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.showBackButton = true,
    this.trailingActions,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return CupertinoPageScaffold(
      backgroundColor: backgroundColor ?? colors.background,
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          title,
          style: TextStyle(color: colors.text),
        ),
        backgroundColor: colors.surface,
        leading: showBackButton && Navigator.canPop(context)
            ? CupertinoNavigationBarBackButton(
                color: colors.primary,
                onPressed: () => Navigator.pop(context),
              )
            : null,
        trailing: trailingActions != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: trailingActions!,
              )
            : null,
      ),
      child: SafeArea(
        child: child,
      ),
    );
  }
}
