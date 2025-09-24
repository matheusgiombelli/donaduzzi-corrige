import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/routes.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/theme/app_colors.dart';
import 'package:donaduzzi_corrige/core/utils/color_utils.dart';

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
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => loading = false);
    Navigator.pushReplacementNamed(context, AppRoutes.app);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    // Cores do formulário
    final primary = colors.primary;
    final accent = colors.callToAction;
    final disabledColor = ColorUtils.darken(colors.callToAction);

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
                      color: primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'BEM-VINDO',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.surface,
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
                          colors: colors,
                        ),
                        const SizedBox(height: 14),

                        _PillField(
                          placeholder: 'Senha',
                          controller: senha,
                          obscureText: obscure,
                          colors: colors,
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

                        // Botão Entrar
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: accent,
                            disabledColor: disabledColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            borderRadius: BorderRadius.circular(28),
                            onPressed: loading ? null : _entrar,
                            child: loading
                                ? CupertinoActivityIndicator(
                                    color: colors.surface,
                                  )
                                : Text(
                                    'Entrar',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: colors.surface,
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

class _PillField extends StatelessWidget {
  const _PillField({
    required this.placeholder,
    required this.controller,
    required this.colors,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final String placeholder;
  final TextEditingController controller;
  final AppColorsBase colors;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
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
          color: colors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(28)),
        ),
        suffix: suffix,
      ),
    );
  }
}
