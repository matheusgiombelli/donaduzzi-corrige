import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/features/main/pages/main_shell.dart';
import 'package:donaduzzi_corrige/features/main/pages/main_shell_professor.dart';
import 'package:donaduzzi_corrige/features/main/pages/main_shell_coordenador.dart';
import 'package:donaduzzi_corrige/features/login/pages/login_page.dart';
import 'package:donaduzzi_corrige/core/pages/splash_page.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/core/network/auth_middleware.dart';
import 'package:donaduzzi_corrige/core/services/permission_service.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String app = '/app'; // Rota genérica (redireciona baseado no tipo)
  static const String appProfessor = '/app/professor';
  static const String appCoordenador = '/app/coordenador';

  static const String initial = splash;
}

/// Provider container global (será inicializado no main.dart)
/// Usado para acessar providers dentro de onGenerateRoute
ProviderContainer? _globalProviderContainer;

/// Define o container global de providers
void setGlobalProviderContainer(ProviderContainer container) {
  _globalProviderContainer = container;
}

/// Cria uma rota sem animação (transição instantânea)
/// Usada para mudanças de contexto de autenticação (login ↔ app)
Route<T> _createNoAnimationRoute<T>({
  required Widget page,
  required RouteSettings settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  // IMPORTANTE: Verifica se a inicialização já foi completada
  // Se ainda não foi, redireciona para splash para aguardar carregamento
  final isInitialized =
      _globalProviderContainer?.read(authInitializedProvider) ?? false;

  // Se não está inicializado e não é a splash, vai para splash
  if (!isInitialized && settings.name != AppRoutes.splash) {
    return _createNoAnimationRoute(
      page: const SplashPage(),
      settings: const RouteSettings(name: AppRoutes.splash),
    );
  }

  // Agora pode verificar autenticação com segurança (dados já carregados)
  final isAuthenticated = _globalProviderContainer
          ?.read(userProvider.notifier)
          .isAuthenticated ??
      false;

  final isTokenValid = _globalProviderContainer
          ?.read(authTokenProvider.notifier)
          .isTokenValid ??
      false;

  // Para estar realmente autenticado, precisa ter usuário E token válido
  final isFullyAuthenticated = isAuthenticated && isTokenValid;

  // Obter o usuário atual para verificações de role
  final currentUser = _globalProviderContainer?.read(userProvider);

  switch (settings.name) {
    case AppRoutes.splash:
      // Splash screen sempre é acessível
      return _createNoAnimationRoute(
        page: const SplashPage(),
        settings: settings,
      );

    case AppRoutes.login:
      // Se já está TOTALMENTE autenticado (usuário + token válido), redireciona para rota correta
      if (isFullyAuthenticated && currentUser != null) {
        final homeRoute = PermissionService.getHomeRouteForUser(currentUser);
        final homePage = homeRoute == AppRoutes.appCoordenador
            ? const MainShellCoordenador()
            : const MainShellProfessor();

        return _createNoAnimationRoute(
          page: homePage,
          settings: RouteSettings(
            name: homeRoute,
            arguments: settings.arguments,
          ),
        );
      }
      return _createNoAnimationRoute(
        page: const LoginPage(),
        settings: settings,
      );

    case AppRoutes.app:
      // Rota genérica - redireciona baseado no tipo de usuário
      if (!isFullyAuthenticated) {
        return _createNoAnimationRoute(
          page: const LoginPage(),
          settings: RouteSettings(
            name: AppRoutes.login,
            arguments: settings.arguments,
          ),
        );
      }

      // Redireciona para a rota correta baseada no tipo de usuário
      if (currentUser != null) {
        final homeRoute = PermissionService.getHomeRouteForUser(currentUser);
        final homePage = homeRoute == AppRoutes.appCoordenador
            ? const MainShellCoordenador()
            : const MainShellProfessor();

        return _createNoAnimationRoute(
          page: homePage,
          settings: RouteSettings(
            name: homeRoute,
            arguments: settings.arguments,
          ),
        );
      }

      // Fallback (não deveria acontecer)
      return _createNoAnimationRoute(
        page: const MainShellProfessor(),
        settings: settings,
      );

    case AppRoutes.appProfessor:
      // Rota específica para professor
      if (!isFullyAuthenticated) {
        return _createNoAnimationRoute(
          page: const LoginPage(),
          settings: RouteSettings(
            name: AppRoutes.login,
            arguments: settings.arguments,
          ),
        );
      }

      // Verifica se o usuário é realmente professor
      if (currentUser != null && PermissionService.isProfessor(currentUser)) {
        return _createNoAnimationRoute(
          page: const MainShellProfessor(),
          settings: settings,
        );
      }

      // Se não for professor, redireciona para rota correta
      if (currentUser != null) {
        final homeRoute = PermissionService.getHomeRouteForUser(currentUser);
        final homePage = homeRoute == AppRoutes.appCoordenador
            ? const MainShellCoordenador()
            : const MainShellProfessor();

        return _createNoAnimationRoute(
          page: homePage,
          settings: RouteSettings(
            name: homeRoute,
            arguments: settings.arguments,
          ),
        );
      }

      return _createNoAnimationRoute(
        page: const LoginPage(),
        settings: RouteSettings(name: AppRoutes.login),
      );

    case AppRoutes.appCoordenador:
      // Rota específica para coordenador
      if (!isFullyAuthenticated) {
        return _createNoAnimationRoute(
          page: const LoginPage(),
          settings: RouteSettings(
            name: AppRoutes.login,
            arguments: settings.arguments,
          ),
        );
      }

      // Verifica se o usuário é realmente coordenador
      if (currentUser != null &&
          PermissionService.isCoordenador(currentUser)) {
        return _createNoAnimationRoute(
          page: const MainShellCoordenador(),
          settings: settings,
        );
      }

      // Se não for coordenador, redireciona para rota correta
      if (currentUser != null) {
        final homeRoute = PermissionService.getHomeRouteForUser(currentUser);
        final homePage = homeRoute == AppRoutes.appCoordenador
            ? const MainShellCoordenador()
            : const MainShellProfessor();

        return _createNoAnimationRoute(
          page: homePage,
          settings: RouteSettings(
            name: homeRoute,
            arguments: settings.arguments,
          ),
        );
      }

      return _createNoAnimationRoute(
        page: const LoginPage(),
        settings: RouteSettings(name: AppRoutes.login),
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