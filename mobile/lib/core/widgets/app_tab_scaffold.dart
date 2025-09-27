import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/theme/app_colors.dart';

class TabConfig {
  final Widget page;
  final IconData icon;
  final String label;
  final String? title;

  const TabConfig({
    required this.page,
    required this.icon,
    required this.label,
    this.title,
  });
}

class AppTabScaffold extends ConsumerWidget {
  final List<TabConfig> tabs;
  final String? defaultTitle;
  final bool showNavigationBar;

  const AppTabScaffold({
    super.key,
    required this.tabs,
    this.defaultTitle,
    this.showNavigationBar = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        iconSize: 28,
        height: 56,
        backgroundColor: colors.surface,
        activeColor: colors.primary,
        inactiveColor: colors.muted,
        border: Border(
          top: BorderSide(
            color: colors.border,
            width: 0.5,
          ),
        ),
        items: tabs
            .map(
              (tab) => BottomNavigationBarItem(
                icon: Icon(tab.icon),
                label: tab.label,
              ),
            )
            .toList(),
      ),
      tabBuilder: (context, index) {
        final tab = tabs[index];
        return _buildTabContent(
          context,
          tab.page,
          tab.title ?? defaultTitle,
          colors,
        );
      },
    );
  }

  CupertinoTabView _buildTabContent(
    BuildContext context,
    Widget child,
    String? title,
    AppColorsBase colors,
  ) {
    return CupertinoTabView(
      builder: (tabContext) {
        if (!showNavigationBar) {
          return child;
        }

        // Cria um Consumer para reagir às mudanças de tema
        return Consumer(
          builder: (_, ref, __) {
            final currentColors = ref.colors;

            return CupertinoPageScaffold(
              backgroundColor: currentColors.background,
              navigationBar: title != null
                  ? CupertinoNavigationBar(
                      middle: Text(
                        title,
                        style: TextStyle(color: currentColors.text),
                      ),
                      backgroundColor: currentColors.surface,
                    )
                  : null,
              child: child,
            );
          },
        );
      },
    );
  }
}