import 'package:flutter/cupertino.dart';
import '../core/app_colors.dart';
import '../widgets/app_list_tile.dart';
import 'avaliacoes_page.dart';

class PeriodoTurmaPage extends StatelessWidget {
  static const route = '/periodo';
  const PeriodoTurmaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final materia = (ModalRoute.of(context)?.settings.arguments as String?) ?? 'Matéria A';
    final turmas = const ['Período/Turma A', 'Período/Turma B', 'Período/Turma C', 'Período/Turma D'];

    void abrirAjuda() {
      showCupertinoDialog(
        context: context,
        builder: (_) => const CupertinoAlertDialog(
          title: Text('Ajuda'),
          content: Padding(padding: EdgeInsets.only(top: 8.0), child: Text('Escolha um período/turma para ver as avaliações disponíveis.')),
        ),
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(materia)),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Text('Períodos/Turmas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const Spacer(),
                CupertinoButton(padding: EdgeInsets.zero, onPressed: abrirAjuda, child: const Icon(CupertinoIcons.info)),
              ],
            ),
            const SizedBox(height: 8),
            ...turmas.map(
              (t) => AppListTile(
                leading: const Icon(CupertinoIcons.person_3_fill, color: AppColors.primary),
                title: t,
                trailing: const Icon(CupertinoIcons.chevron_forward),
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (_) => AvaliacoesPage(),
                    settings: RouteSettings(arguments: {'materia': materia, 'turma': t}),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
