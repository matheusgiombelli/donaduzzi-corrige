import 'package:flutter/cupertino.dart';
import '../../core/app_colors.dart';

class VisualizarQuestoesMateriaPage extends StatelessWidget {
  final String materia;
  final List<String> questoes;

  const VisualizarQuestoesMateriaPage({super.key, required this.materia, required this.questoes});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      // aqui NÃO pode ser const porque 'materia' é variável; desativa animação
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Voltar',
        middle: Text(materia),
        transitionBetweenRoutes: false,
      ),
      child: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: questoes.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Banco de Questões - $materia', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                ],
              );
            }
            final q = questoes[index - 1];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: CupertinoColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 4, offset: Offset(0, 2))],
                border: Border.all(color: AppColors.primary.withOpacity(.08)),
              ),
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                onPressed: () {
                  // dialog simples com detalhes (mock)
                  showCupertinoDialog(
                    context: context,
                    builder: (_) => CupertinoAlertDialog(
                      title: Text(q),
                      content: const Padding(
                        padding: EdgeInsets.only(top: 8.0),
                        child: Text('Detalhes da questão mock. Aqui você pode mostrar enunciado, alternativas, etc.'),
                      ),
                      actions: [CupertinoDialogAction(child: const Text('Fechar'), onPressed: () => Navigator.of(context).pop())],
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(.08), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(CupertinoIcons.doc_plaintext, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(q, style: const TextStyle(fontSize: 16))),
                    const Icon(CupertinoIcons.chevron_forward),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}