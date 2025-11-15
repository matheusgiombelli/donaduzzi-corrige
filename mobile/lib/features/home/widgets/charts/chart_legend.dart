import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/features/home/models/chart_data.dart';

/// Widget reutilizável para exibir legendas de gráficos
class ChartLegend extends ConsumerWidget {
  final List<ChartLegendItem> items;
  final double spacing;
  final double iconSize;

  const ChartLegend({
    super.key,
    required this.items,
    this.spacing = 16.0,
    this.iconSize = 12.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          _LegendItem(
            item: items[i],
            iconSize: iconSize,
            textColor: colors.text,
          ),
          if (i < items.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

/// Item individual de legenda
class _LegendItem extends StatelessWidget {
  final ChartLegendItem item;
  final double iconSize;
  final Color textColor;

  const _LegendItem({
    required this.item,
    required this.iconSize,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Círculo colorido
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        // Label
        Text(
          item.label,
          style: TextStyle(
            fontSize: 12,
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
