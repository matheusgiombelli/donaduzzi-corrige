// lib/features/login/pages/login_page.dart
import 'package:flutter/cupertino.dart';
import 'package:donaduzzi_corrige/core/theme/app_colors.dart';
import 'package:donaduzzi_corrige/core/widgets/tab_scaffold.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  bool loading = false;
  bool obscure = true;

  Future<void> _entrar() async {
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => loading = false);
    Navigator.of(context).pushReplacement(
      CupertinoPageRoute(builder: (_) => const AppNavBar()),
    );
  }

  // deixa o primary um pouco mais escuro para o botão em estado de loading
  Color _darken(Color color, [double amount = .12]) {
    final hsl = HSLColor.fromColor(color);
    final darker =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darker.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.light.primary; // Cor principal para o formulário
    final accent = AppColors.light.callToAction; // Cor principal para o botão
    final disabledColor = _darken(AppColors.light.callToAction); // Cor para o estado de carregamento (light mode)
    final darkThemeDisabledColor = _darken(AppColors.dark.callToAction); // Cor para o estado de carregamento (dark mode futuro)

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // LOGO (ajuste o path conforme nota abaixo)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Image.asset(
                      'assets/images/logocorrigedonaduzzi.png',
                      height: 56,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // CARTÃO vinho
                  Container(
                    decoration: BoxDecoration(
                      color: primary,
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
                            color: CupertinoColors.white,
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
                        ),
                        const SizedBox(height: 14),

                        _PillField(
                          placeholder: 'Senha',
                          controller: senha,
                          obscureText: obscure,
                          suffix: CupertinoButton(
                            padding: const EdgeInsets.only(right: 12),
                            minSize: 0,
                            onPressed: () =>
                                setState(() => obscure = !obscure),
                            child: Icon(
                              obscure
                                  ? CupertinoIcons.eye_slash
                                  : CupertinoIcons.eye,
                              color: CupertinoColors.systemGrey,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Botão Entrar — cor mais clara para destaque
                        SizedBox(
                          width: double.infinity,
                          child: CupertinoButton(
                            color: accent,
                            disabledColor: disabledColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            borderRadius: BorderRadius.circular(28),
                            onPressed: loading ? null : _entrar,
                            child: loading
                                ? const CupertinoActivityIndicator(color: CupertinoColors.systemGrey)
                                : const Text(
                                    'Entrar',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: CupertinoColors.white,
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
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final String placeholder;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            spreadRadius: -2,
            offset: Offset(0, 2),
            color: Color(0x22000000),
          )
        ],
      ),
      child: CupertinoTextField(
        controller: controller,
        obscureText: obscureText,
        placeholder: placeholder,
        keyboardType: keyboardType,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
        suffix: suffix,
      ),
    );
  }
}
