import 'package:flutter/cupertino.dart';

class QuestoesTab extends StatelessWidget {
  QuestoesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final questoes = List.generate(5, (i) => 'Questão ${i + 1} (mock)');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Banco de Questões', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...questoes.map((q) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CupertinoButton(
            color: CupertinoColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            onPressed: () {},
            child: Row(
              children: [
                const Icon(CupertinoIcons.doc_text),
                const SizedBox(width: 8),
                Expanded(child: Text(q)),
                const Icon(CupertinoIcons.chevron_forward),
              ],
            ),
          ),
        )),
      ],
    );
  }
}
