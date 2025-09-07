import 'package:flutter/cupertino.dart';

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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Configurações', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Text('Usar dados móveis')),
            CupertinoSwitch(
              value: useMobileData,
              onChanged: (v) => setState(() => useMobileData = v)
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: Text('Tema escuro')),
            CupertinoSwitch(
              value: darkTheme,
              onChanged: (v) => setState(() => darkTheme = v)
            ),
          ],
        ),
      ],
    );
  }
}