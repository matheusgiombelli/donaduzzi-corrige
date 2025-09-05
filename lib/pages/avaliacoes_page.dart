import 'package:flutter/cupertino.dart';
import '../core/app_colors.dart';
import '../widgets/app_card_tile.dart';
import 'visualizar_prova_page.dart';
import 'corrigir_resumo_page.dart';

class AvaliacoesPage extends StatelessWidget {
  static const route = '/avaliacoes';
  AvaliacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments as Map?) ?? {};
    final turma = (args['turma'] as String?) ?? 'Período/Turma A';
    final materia = (args['materia'] as String?) ?? 'Matéria A';
    final provas = const ['Prova A', 'Prova B', 'Prova C', 'Prova D'];

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text('Avaliações • $turma')),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Provas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...provas.map(
              (p) => AppCardTile(
                title: p,
                subtitle: 'Última modificação: hoje (mock)',
                leading: const Icon(CupertinoIcons.doc_text, color: AppColors.primary),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      onPressed: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => VisualizarProvaPage(),
                          settings: RouteSettings(arguments: p),
                        ),
                      ),
                      child: const Icon(CupertinoIcons.eye),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      onPressed: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => CorrigirResumoPage(),
                          settings: RouteSettings(arguments: {'prova': p, 'disciplina': materia}),
                        ),
                      ),
                      child: const Icon(CupertinoIcons.checkmark_seal),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
