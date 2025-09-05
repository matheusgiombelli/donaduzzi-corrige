import 'package:flutter/cupertino.dart';

class ConfiguracoesTab extends StatefulWidget {
  ConfiguracoesTab({super.key});

  @override
  State<ConfiguracoesTab> createState() => _ConfiguracoesTabState();
}

class _ConfiguracoesTabState extends State<ConfiguracoesTab> {
  bool notificacoes = true;
  bool dadosMoveis = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Configurações', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Text('Notificações')),
            CupertinoSwitch(value: notificacoes, onChanged: (v) => setState(() => notificacoes = v)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: Text('Usar dados móveis')),
            CupertinoSwitch(value: dadosMoveis, onChanged: (v) => setState(() => dadosMoveis = v)),
          ],
        ),
        const SizedBox(height: 8),
        CupertinoButton(
          onPressed: () {
            showCupertinoDialog(
              context: context,
              builder: (_) => const CupertinoAlertDialog(
                title: Text('Sobre'),
                content: Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('Donaduzzi Corrige — protótipo Web.'),
                ),
              ),
            );
          },
          child: const Text('Sobre'),
        ),
      ],
    );
  }
}
