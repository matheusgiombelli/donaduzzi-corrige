import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/utils/color_utils.dart';

/// Gráfico de barras simples para exibir dados categóricos.
///
/// Recebe um Map com String como chave (label) e int como valor (quantidade).
class SimpleBarChart extends ConsumerWidget {
  final Map<String, int> data;

  const SimpleBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;
    final primary = colors.primary;
    final accent = ColorUtils.lighten(primary, 0.22);

    final items = data.entries.toList();
    final maxValue = items.isEmpty
        ? 1
        : items.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    const double maxBarHeight = 140;

    return Column(
      children: [
        // Legenda (bolinhas)
        Row(
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Série: 1',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.text,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Série: 2',
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Gráfico
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(items.length, (i) {
                  final label = items[i].key;
                  final value = items[i].value;
                  final normalized =
                      maxValue == 0 ? 0.0 : (value / maxValue);
                  final barHeight =
                      (normalized * maxBarHeight).clamp(6.0, maxBarHeight);

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Valor no topo da barra
                          Text(
                            value.toString(),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: colors.text,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Barra em si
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
                              boxShadow: [
                                BoxShadow(
                                  color: colors.border.withValues(alpha: 0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Label (sem rotação, centralizado e com quebra se necessário)
                          SizedBox(
                            height: 40,
                            child: Center(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: colors.text,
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
