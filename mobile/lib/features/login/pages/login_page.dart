import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/routes.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/theme/app_colors.dart';
import 'package:donaduzzi_corrige/core/utils/color_utils.dart';
import 'package:donaduzzi_corrige/core/network/auth_middleware.dart';
import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/features/login/services/auth_service.dart';
import 'package:donaduzzi_corrige/features/prova/providers/prova_provider.dart';
import 'package:donaduzzi_corrige/features/questoes/providers/questoes_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  bool loading = false;
  bool obscure = true;

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    // Validações
    final emailText = email.text.trim();
    final senhaText = senha.text;

    if (emailText.isEmpty || senhaText.isEmpty) {
      _showErrorDialog('Por favor, preencha todos os campos.');
      return;
    }

    // Validação de formato de email básica
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(emailText)) {
      _showErrorDialog('Por favor, insira um email válido.');
      return;
    }

    if (senhaText.length < 6) {
      _showErrorDialog('A senha deve ter pelo menos 6 caracteres.');
      return;
    }

    setState(() => loading = true);

    try {
      // Chamar API de login
      final authService = ref.read(authServiceProvider);
      final response = await authService.login(
        emailText,
        senhaText,
      );

      // Salvar tokens (access + refresh) usando AuthTokenNotifier
      await ref.read(authTokenProvider.notifier).setToken(
            response.accessToken,
            refreshToken: response.refreshToken,
          );

      // Salvar dados do usuário usando UserNotifier
      await ref.read(userProvider.notifier).setUser(response.user);

      // CRÍTICO: Invalida TODOS os providers de dados para limpar cache de usuário anterior
      // Isso garante que os dados do novo usuário sejam carregados do servidor
      ref.invalidate(provasProvider);
      ref.invalidate(disciplinasProvider);

      if (!mounted) return;

      // Navegar para a tela principal e limpar histórico
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.app,
        (route) => false, // Remove todas as rotas anteriores
      );
    } on AuthException catch (e) {
      // Erro de autenticação (credenciais inválidas, etc)
      if (mounted) {
        _showErrorDialog(e.message);
      }
    } catch (e) {
      // Erro inesperado
      if (mounted) {
        _showErrorDialog('Erro inesperado ao fazer login. Tente novamente.');
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void _showErrorDialog(String message) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Erro ao fazer login'),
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

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;
    final isDark = ref.isDark;

    // Opção 1: Card neutro no dark mode (estilo Apple)
    final cardColor = isDark
        ? const Color(0xFF1C1C1E)  // Cinza escuro Apple no dark
        : colors.primary;  // Vermelho no modo claro

    final fieldColor = isDark
        ? const Color(0xFF2C2C2E)  // Cinza mais claro para os campos
        : colors.surface;  // Branco no modo claro

    // Usa a mesma cor do botão em ambos os modos
    final accent = AppColors.light.callToAction;  // #C62828 em ambos os modos
    final disabledColor = ColorUtils.darken(accent);

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // LOGO
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: SvgPicture.asset(
                      'assets/images/donaduzzi-corrige-logo.svg',
                      height: 56,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // CARTÃO principal
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'BEM-VINDO',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFFFFFF),  // Branco fixo em ambos os modos
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 20),

                        _PillField(
                          placeholder: 'Email',
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          fieldColor: fieldColor,
                        ),
                        const SizedBox(height: 14),

                        _PillField(
                          placeholder: 'Senha',
                          controller: senha,
                          obscureText: obscure,
                          fieldColor: fieldColor,
                          suffix: CupertinoButton(
                            padding: const EdgeInsets.only(right: 12),
                            onPressed: () => setState(() => obscure = !obscure),
                            child: Icon(
                              obscure
                                  ? PhosphorIconsRegular.eyeSlash
                                  : PhosphorIconsRegular.eye,
                              color: colors.muted,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Botão Entrar (Squircle Apple)
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: accent,
                            disabledColor: disabledColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            borderRadius: BorderRadius.circular(12),  // Squircle Apple (raio menor, mais característico)
                            onPressed: loading ? null : _entrar,
                            child: loading
                                ? const CupertinoActivityIndicator(
                                    color: Color(0xFFFFFFFF),  // Sempre branco
                                  )
                                : const Text(
                                    'Entrar',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Color(0xFFFFFFFF),  // Sempre branco
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillField extends ConsumerWidget {
  const _PillField({
    required this.placeholder,
    required this.controller,
    required this.fieldColor,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final String placeholder;
  final TextEditingController controller;
  final Color fieldColor;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Container(
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(0, 2),
            color: colors.border.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: CupertinoTextField(
        controller: controller,
        obscureText: obscureText,
        placeholder: placeholder,
        keyboardType: keyboardType,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        style: TextStyle(color: colors.text),
        placeholderStyle: TextStyle(color: colors.muted),
        decoration: BoxDecoration(
          color: fieldColor,
          borderRadius: const BorderRadius.all(Radius.circular(28)),
        ),
        suffix: suffix,
      ),
    );
  }
}
