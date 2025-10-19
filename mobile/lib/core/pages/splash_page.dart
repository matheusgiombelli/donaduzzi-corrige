import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/core/network/auth_middleware.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/routes.dart';

// Splash screen que aguarda a inicialização da autenticação antes de decidir qual rota inicial mostrar
class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final authInit = ref.watch(authInitializationProvider);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: authInit.when(
        data: (_) {
          // Inicialização completa - redireciona para a rota apropriada
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final isAuthenticated =
                ref.read(userProvider.notifier).isAuthenticated;
            final isTokenValid =
                ref.read(authTokenProvider.notifier).isTokenValid;

            // Valida se está autenticado E se o token é válido
            final shouldGoToApp = isAuthenticated && isTokenValid;
            final targetRoute = shouldGoToApp ? AppRoutes.app : AppRoutes.login;

            // Se estava autenticado mas token expirou, limpa dados
            if (isAuthenticated && !isTokenValid) {
              ref.read(authTokenProvider.notifier).clearToken();
              ref.read(userProvider.notifier).clearUser();
            }

            if (context.mounted) {
              Navigator.of(context).pushReplacementNamed(targetRoute);
            }
          });

          // Mostra loading enquanto aguarda o redirecionamento
          return Center(
            child: CupertinoActivityIndicator(
              radius: 16,
              color: colors.primary,
            ),
          );
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo ou nome do app
              Text(
                'Donaduzzi',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
              Text(
                'CORRIGE',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  color: colors.text,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 40),
              CupertinoActivityIndicator(
                radius: 16,
                color: colors.primary,
              ),
            ],
          ),
        ),
        error: (error, stack) {
          // Em caso de erro, vai para login
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.login);
            }
          });

          return Center(
            child: CupertinoActivityIndicator(
              radius: 16,
              color: colors.primary,
            ),
          );
        },
      ),
    );
  }
}
