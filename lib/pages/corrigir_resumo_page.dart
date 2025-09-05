import 'package:flutter/cupertino.dart';

class CorrigirResumoPage extends StatelessWidget {
  static const route = '/corrigir-resumo';
  CorrigirResumoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments as Map?) ?? {};
    final prova = (args['prova'] as String?) ?? 'Prova A';
    final disciplina = (args['disciplina'] as String?) ?? 'Matéria A';

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Resumo da Correção')),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('ID Prova: #000123\nDisciplina: $disciplina\nTítulo: $prova'),
            const SizedBox(height: 10),
            const Text('Respostas detectadas (mock): A, B, C, D, E'),
            const SizedBox(height: 6),
            const Text('Acertos: 24/30'),
            const SizedBox(height: 12),
            CupertinoButton.filled(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Concluir correção'),
            ),
          ],
        ),
      ),
    );
  }
}
