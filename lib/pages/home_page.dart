// lib/pages/home_page.dart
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
                child: _SimpleBarChart(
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

/// Gráfico de barras simples (labels sem rotação).
/// - `data` é Map<materia, quantidade>
class _SimpleBarChart extends StatelessWidget {
  final Map<String, int> data;
  const _SimpleBarChart({required this.data});

  // gera um tom mais claro a partir de AppColors.primary
  Color _lighten(Color color, [double amount = .18]) {
    final hsl = HSLColor.fromColor(color);
    final lighter = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return lighter.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final accent = _lighten(primary, .22);

    final items = data.entries.toList();
    final maxValue = items.isEmpty ? 1 : items.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    const double maxBarHeight = 140;

    return Column(
      children: [
        // legenda (bolinhas)
        Row(
          children: [
            Row(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: primary, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('Série: 1', style: TextStyle(fontSize: 13)),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                const Text('Série: 2', style: TextStyle(fontSize: 13)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        // gráfico
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(items.length, (i) {
                final label = items[i].key;
                final value = items[i].value;
                final normalized = maxValue == 0 ? 0.0 : (value / maxValue);
                final barHeight = (normalized * maxBarHeight).clamp(6.0, maxBarHeight);

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // valor no topo da barra
                        Text(
                          value.toString(),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        // barra em si
                        Container(
                          height: barHeight,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [primary, accent],
                            ),
                            boxShadow: const [
                              BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3))
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // label (sem rotação, centralizado e com quebra se necessário)
                        SizedBox(
                          height: 40,
                          child: Center(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          }),
        ),
      ],
    );
  }
}
