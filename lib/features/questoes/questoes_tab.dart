// lib/features/questoes/questoes_tab.dart
import 'package:flutter/cupertino.dart';
import '../../core/app_colors.dart';
import 'visualizar_questoes_materia_page.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class QuestoesTabPage extends StatelessWidget {
  const QuestoesTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> materias = [
      {'nome': 'Matéria A', 'count': 2},
      {'nome': 'Matéria B', 'count': 1},
      {'nome': 'Matéria C', 'count': 0},
      {'nome': 'Matéria D', 'count': 3},
    ];

    final Map<String, int> data = {
      for (var m in materias) m['nome'] as String: (m['count'] as int)
    };

    return CupertinoPageScaffold(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecione a matéria',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              ...materias.map((m) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.04),
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                    border: Border.all(
                      color: const Color.fromRGBO(0, 0, 0, 0.06),
                    ),
                  ),
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    onPressed: () {
                      final demoQuestoes = <Map<String, String>>[
                        {'id': '1', 'texto': '${m['nome']} - Questão 1: Enunciado exemplo'},
                        {'id': '2', 'texto': '${m['nome']} - Questão 2: Enunciado exemplo'},
                      ];

                      final List<String> questoesTextos =
                          demoQuestoes.map((q) => q['texto'] ?? '').toList();

                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (_) => VisualizarQuestoesMateriaPage(
                            materia: m['nome'] as String,
                            questoes: questoesTextos,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            PhosphorIconsFill.files,
                            color: AppColors.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            m['nome'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Text(
                          '${m['count']}',
                          style: const TextStyle(
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          PhosphorIconsRegular.caretRight,
                          color: CupertinoColors.systemGrey,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),

              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(top: 8, bottom: 24),
                decoration: BoxDecoration(
                  color: CupertinoColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.03),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Questões por Matéria',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(height: 240, child: SimpleBarChart(data: data)),
                  ],
                ),
              ),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}

class SimpleBarChart extends StatelessWidget {
  final Map<String, int> data;
  const SimpleBarChart({required this.data, super.key});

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
    final maxValue = items.isEmpty
        ? 1
        : items.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    const double maxBarHeight = 140;

    return Column(
      children: [
        Row(
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration:
                      BoxDecoration(color: primary, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                const Text('Série: 1', style: TextStyle(fontSize: 13)),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration:
                      BoxDecoration(color: accent, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                const Text('Série: 2', style: TextStyle(fontSize: 13)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(items.length, (i) {
                  final label = items[i].key;
                  final value = items[i].value;
                  final normalized = maxValue == 0 ? 0.0 : (value / maxValue);
                  final barHeight =
                      (normalized * maxBarHeight).clamp(6.0, maxBarHeight);

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            value.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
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
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 40,
                            child: Center(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}
