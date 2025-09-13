// lib/features/ajustes/pages/ajustes_page.dart
import 'package:flutter/cupertino.dart';
import '../../../core/app_colors.dart'; // ajuste o caminho conforme sua estrutura

class AjustesPage extends StatefulWidget {
  const AjustesPage({super.key});

  @override
  State<AjustesPage> createState() => _AjustesPageState();
}

class _AjustesPageState extends State<AjustesPage> {
  bool useMobileData = false;
  bool darkTheme = false;

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Configurações',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Expanded(child: Text('Usar dados móveis')),
                      CupertinoSwitch(
                        value: useMobileData,
                        onChanged: (v) => setState(() => useMobileData = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Expanded(child: Text('Tema escuro')),
                      CupertinoSwitch(
                        value: darkTheme,
                        onChanged: (v) => setState(() => darkTheme = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 🔴 Botão de Logoff fixado no rodapé
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  // Aqui você pode colocar o logout real:
                  // ex: AuthService.logout(); Navigator.pushReplacementNamed(context, '/login');
                  showCupertinoDialog(
                    context: context,
                    builder: (_) => CupertinoAlertDialog(
                      title: const Text('Sair da conta'),
                      content: const Text('Deseja realmente sair?'),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('Cancelar'),
                          onPressed: () => Navigator.pop(context),
                        ),
                        CupertinoDialogAction(
                          isDestructiveAction: true,
                          onPressed: () {
                            Navigator.pop(context);
                            // ação real de logout
                          },
                          child: const Text('Sair'),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.08),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Sair da Conta',
                      style: TextStyle(
                        color: CupertinoColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
