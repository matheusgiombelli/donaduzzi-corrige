import 'package:flutter/cupertino.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page_scaffold.dart';
import '../../../../widgets/app_list_tile.dart';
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

    return AppPageScaffold(
      title: materia,
      trailingActions: [
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: abrirAjuda,
          child: Icon(CupertinoIcons.info, color: AppColors.light.muted),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            children: [
              Text('Períodos/Turmas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          ...turmas.map(
            (t) => AppListTile(
              leading: Icon(CupertinoIcons.person_3_fill, color: AppColors.light.primary),
              title: t,
              trailing: Icon(CupertinoIcons.chevron_forward, color: AppColors.light.primary),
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
    );
  }
}