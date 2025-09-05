import 'package:flutter/cupertino.dart';

class ImportarQuestaoPage extends StatelessWidget {
  static const route = '/importar-questao';
  ImportarQuestaoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text('Importar questão')),
      child: SafeArea(
        child: Center(child: Text('Lista de questões (mock)')),
      ),
    );
  }
}
