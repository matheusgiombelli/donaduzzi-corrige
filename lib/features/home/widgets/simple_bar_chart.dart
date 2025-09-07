import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../core/theme/app_colors.dart';

class SimpleBarChart extends StatelessWidget {
  final Map<String, int> data;
  const SimpleBarChart({super.key, required this.data});

  // gera um tom mais claro a partir de AppColors.primary
  Color _lighten(Color color, [double amount = .18]) {
    final hsl = HSLColor.fromColor(color);
    final lighter = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return lighter.toColor();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.light.primary;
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