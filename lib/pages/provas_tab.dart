import 'package:flutter/cupertino.dart';

class ProvasTab extends StatelessWidget {
  ProvasTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Provas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        CupertinoButton.filled(
          onPressed: () {},
          child: const Text('Nova Prova (mock)'),
        ),
      ],
    );
  }
}
