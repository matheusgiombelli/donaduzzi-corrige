import 'package:flutter/cupertino.dart';
import '../core/app_colors.dart';
import 'periodo_turma_page.dart';
import '../widgets/app_list_tile.dart';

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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Selecione a matéria', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...materias.map(
          (m) => _MateriaCard(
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
      ],
    );
  }
}

class _MateriaCard extends StatelessWidget {
  final String titulo;
  final VoidCallback onOpen;
  final VoidCallback onHelp;
  const _MateriaCard({required this.titulo, required this.onOpen, required this.onHelp});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(16),
        onPressed: onOpen,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(12)),
              child: const Icon(CupertinoIcons.book_fill, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
            CupertinoButton(padding: const EdgeInsets.symmetric(horizontal: 6), onPressed: onHelp, child: const Icon(CupertinoIcons.info, color: AppColors.muted)),
            const SizedBox(width: 6),
            const Icon(CupertinoIcons.chevron_forward),
          ],
        ),
      ),
    );
  }
}
