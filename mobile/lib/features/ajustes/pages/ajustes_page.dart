import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/routes.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/theme/theme_provider.dart';
import 'package:donaduzzi_corrige/core/network/auth_middleware.dart';
import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/features/ajustes/providers/mobile_data_provider.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';

class AjustesPage extends ConsumerWidget {
  const AjustesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final isDarkTheme = ref.watch(themeProvider);
    final useMobileData = ref.watch(mobileDataProvider);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Lista de configurações
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Seção: Preferências
                  const _SectionHeader(
                    title: 'Preferências',
                    icon: PhosphorIconsRegular.sliders,
                  ),
                  const SizedBox(height: 12),

                  // Card de configurações
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: colors.text.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Usar dados móveis
                        _SettingItem(
                          icon: PhosphorIconsRegular.cellSignalFull,
                          title: 'Usar dados móveis',
                          subtitle: 'Permitir download usando rede celular',
                          value: useMobileData,
                          onChanged: (_) => ref
                              .read(mobileDataProvider.notifier)
                              .toggle(),
                        ),

                        // Divider
                        Padding(
                          padding: const EdgeInsets.only(left: 56),
                          child: Container(
                            height: 1,
                            color: colors.border,
                          ),
                        ),

                        // Tema escuro
                        _SettingItem(
                          icon: PhosphorIconsRegular.moon,
                          title: 'Tema escuro',
                          subtitle: 'Ativar modo escuro',
                          value: isDarkTheme,
                          onChanged: (_) =>
                              ref.read(themeProvider.notifier).toggleTheme(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Botão de logout fixado no rodapé
            const _LogoutButton(),
          ],
        ),
      ),
    );
  }
}

/// Widget para cabeçalho de seção
class _SectionHeader extends ConsumerWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: colors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
        ),
      ],
    );
  }
}

/// Widget para item de configuração
class _SettingItem extends ConsumerWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Ícone
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 12),

          // Textos
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),

          // Switch
          CupertinoSwitch(
            value: value,
            activeTrackColor: colors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// Widget para botão de logout
class _LogoutButton extends ConsumerWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () => _showLogoutDialog(context, ref),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: colors.error,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: colors.error.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIconsRegular.signOut,
                color: colors.surface,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Sair da Conta',
                style: TextStyle(
                  color: colors.surface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Deseja realmente sair da sua conta?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          CupertinoDialogAction(
            child: const Text('Sair'),
            onPressed: () async {
              // Fecha o diálogo primeiro
              Navigator.of(dialogContext).pop();

              // Limpa o token de autenticação
              await ref.read(authTokenProvider.notifier).clearToken();

              // Limpa os dados do usuário
              await ref.read(userProvider.notifier).clearUser();

              // CRÍTICO: Invalida TODOS os providers de dados para limpar cache
              // Isso garante que ao fazer login com outra conta, os dados sejam recarregados
              ref.invalidate(provasProvider);
              ref.invalidate(disciplinasProvider);

              // Navega para a tela de login usando o Navigator RAIZ e limpa o histórico
              // IMPORTANTE: rootNavigator: true é necessário porque estamos dentro de uma tab
              if (context.mounted) {
                Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false, // Remove todas as rotas anteriores
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
