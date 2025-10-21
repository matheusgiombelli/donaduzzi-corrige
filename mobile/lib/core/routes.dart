import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/features/main/pages/main_shell.dart';
import 'package:donaduzzi_corrige/features/login/pages/login_page.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';

class AppRoutes {
  static const String login = '/login';
  static const String app = '/app';

  static const String initial = login;
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.login:
      return CupertinoPageRoute(
        settings: settings,
        builder: (_) => const LoginPage(),
      );

    case AppRoutes.app:
      return CupertinoPageRoute(
        settings: settings,
        builder: (_) => const MainShell(),
      );

    default:
      return CupertinoPageRoute(
        settings: settings,
        builder: (_) => const _NotFoundPage(),
      );
  }
}

// Página 404
class _NotFoundPage extends ConsumerWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Página não encontrada',
      showBackButton: true,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                PhosphorIconsRegular.warningCircle,
                size: 64,
                color: colors.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '404',
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.bold,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Página não encontrada',
              style: TextStyle(
                fontSize: 16,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 40),
            CupertinoButton(
              color: colors.primary,
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.login,
              ),
              child: Text(
                'Voltar ao início',
                style: TextStyle(
                  color: colors.surface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}