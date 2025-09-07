import 'package:flutter/cupertino.dart';
import '../../../../core/theme/app_colors.dart';
import 'periodo_turma_page.dart';
import '../widgets/materia_card.dart';
import '../widgets/simple_bar_chart.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _abrirAjuda(BuildContext context, String titulo, String texto) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(titulo),
        content: Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(texto)),
        actions: [CupertinoDialogAction(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materias = const ['Matéria A', 'Matéria B', 'Matéria C', 'Matéria D'];

    // exemplo de contagem de provas por matéria (substitua pelos dados reais)
    final Map<String, int> provasPorMateria = {
      'Matéria A': 3,
      'Matéria B': 7,
      'Matéria C': 11,
      'Matéria D': 5,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Olá Professor', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),

        // cards de matéria
        ...materias.map(
          (m) => MateriaCard(
            titulo: m,
            onOpen: () => Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (_) => const PeriodoTurmaPage(),
                settings: RouteSettings(arguments: m),
              ),
            ),
            onHelp: () => _abrirAjuda(context, 'Ajuda - $m', 'Veja as turmas/períodos desta matéria e acesse as avaliações.'),
          ),
        ),

        const SizedBox(height: 18),

        // Card do gráfico
        Container(
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: CupertinoColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Provas por Matéria', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              SizedBox(
                height: 240,
                child: SimpleBarChart(
                  data: provasPorMateria,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}