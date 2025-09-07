import 'package:flutter/cupertino.dart';
import 'package:donaduzzi_corrige/core/widgets/app_page_scaffold.dart';
import 'package:donaduzzi_corrige/features/home/widgets/prova_card_list.dart';

class AvaliacoesPage extends StatelessWidget {
  static const route = '/avaliacoes';
  AvaliacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments as Map?) ?? {};
    final turma = (args['turma'] as String?) ?? 'Período/Turma A';
    final materia = (args['materia'] as String?) ?? 'Matéria A';
    final provas = const ['Prova A', 'Prova B', 'Prova C', 'Prova D'];

    return AppPageScaffold(
      title: 'Avaliações • $turma',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProvaCardList(provas: provas, materia: materia),
        ],
      ),
    );
  }
}