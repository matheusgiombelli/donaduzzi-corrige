import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/routes.dart';
import 'tabs_scaffold.dart';

class LoginPage extends StatefulWidget {
  static const route = '/login';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // mock
    setState(() => loading = false);
    // TODO: integrar com seu backend de autenticação
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.tabs);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.primary,
      child: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Placeholder de logo
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.checklist_rounded, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                Text('Donaduzzi Corrige',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    )),
                const SizedBox(height: 18),
                CupertinoTextField(
                  controller: email,
                  placeholder: 'Email',
                ),
                const SizedBox(height: 12),
                CupertinoTextField(
                  controller: senha,
                  placeholder: 'Senha',
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton.filled(
                    onPressed: loading ? null : _entrar,
                    child: loading
                        ? const CupertinoActivityIndicator()
                        : const Text('Entrar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}