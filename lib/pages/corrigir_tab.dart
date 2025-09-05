import 'package:flutter/cupertino.dart';

class CorrigirTab extends StatelessWidget {
  CorrigirTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text('Correção de Provas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        SizedBox(height: 12),
        Center(child: Text('Scanner/Importar – mock (Web)')),
      ],
    );
  }
}
