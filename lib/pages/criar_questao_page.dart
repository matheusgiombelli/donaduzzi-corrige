import 'package:flutter/cupertino.dart';

class CriarQuestaoPage extends StatelessWidget {
  static const route = '/criar-questao';
  CriarQuestaoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text('Criar questão')),
      child: SafeArea(
        child: Center(child: Text('Formulário de criação (mock)')),
      ),
    );
  }
}
