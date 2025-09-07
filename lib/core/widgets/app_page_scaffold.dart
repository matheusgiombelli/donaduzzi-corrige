import 'package:flutter/cupertino.dart';
import '../theme/app_colors.dart';

class AppPageScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  final bool showBackButton;
  final List<Widget>? trailingActions;

  const AppPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.showBackButton = true,
    this.trailingActions,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(title),
        leading: showBackButton && Navigator.canPop(context)
            ? CupertinoNavigationBarBackButton(
                color: AppColors.light.primary,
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