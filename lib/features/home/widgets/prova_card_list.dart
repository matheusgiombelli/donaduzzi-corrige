import 'package:flutter/cupertino.dart';
import 'package:donaduzzi_corrige/core/app_colors.dart';
import 'package:donaduzzi_corrige/widgets/app_card_tile.dart';
import 'package:donaduzzi_corrige/pages/visualizar_prova_page.dart';
import 'package:donaduzzi_corrige/features/home/pages/corrigir_resumo_page.dart';

class ProvaCardList extends StatelessWidget {
  final List<String> provas;
  final String materia;

  const ProvaCardList({
    super.key,
    required this.provas,
    required this.materia,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}