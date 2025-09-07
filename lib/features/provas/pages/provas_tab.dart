// lib/features/provas/pages/provas_tab.dart
import 'package:flutter/cupertino.dart';
import 'prova_wizard.dart';

class ProvasTab extends StatelessWidget {
  const ProvasTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(  
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Provas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        CupertinoButton.filled(
          onPressed: () {
            Navigator.of(context).push(
              CupertinoPageRoute(builder: (_) => const ProvaWizardPage()),
            );
          },
          child: const Text('Nova Prova (mock)'),
        ),
        const SizedBox(height: 18),
        const Text(
          'Minhas Provas (mock)', 
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        // Lista simples de mock (futuro: carregar do backend)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('— Nenhuma prova cadastrada (mock).'),
        ),
      ],
    );
  }
}
