import 'package:fl_chart/fl_chart.dart' as fl;
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/utils/color_utils.dart';
import 'package:donaduzzi_corrige/features/home/models/chart_data.dart' as models;
import 'package:donaduzzi_corrige/features/home/widgets/charts/chart_legend.dart';

/// Widget modular de gráfico de barras usando fl_chart
///
/// Este widget recebe dados via models.BarChartData model e renderiza um gráfico
/// de barras theme-aware com animações suaves e design consistente.
class BarChartWidget extends ConsumerWidget {
  final models.BarChartData chartData;
  final double height;
  final bool showLegend;

  const BarChartWidget({
    super.key,
    required this.chartData,
    this.height = 200,
    this.showLegend = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título do gráfico
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            chartData.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
          ),
        ),

        // Legenda (se houver)
        if (showLegend && chartData.legends != null && chartData.legends!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ChartLegend(items: chartData.legends!),
          ),

        // Gráfico
        SizedBox(
          height: height,
          child: _BarChartContent(
            chartData: chartData,
            primaryColor: colors.primary,
            textColor: colors.text,
            borderColor: colors.border,
            backgroundColor: colors.surface,
          ),
        ),
      ],
    );
  }
}

/// Conteúdo interno do gráfico de barras
class _BarChartContent extends StatelessWidget {
  final models.BarChartData chartData;
  final Color primaryColor;
  final Color textColor;
  final Color borderColor;
  final Color backgroundColor;

  const _BarChartContent({
    required this.chartData,
    required this.primaryColor,
    required this.textColor,
    required this.borderColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return fl.BarChart(
      fl.BarChartData(
        alignment: fl.BarChartAlignment.spaceAround,
        maxY: _calculateMaxY(),
        barTouchData: _buildBarTouchData(),
        titlesData: _buildTitlesData(),
        borderData: fl.FlBorderData(show: false),
        gridData: fl.FlGridData(show: false),
        barGroups: _buildBarGroups(),
        backgroundColor: backgroundColor,
      ),
    );
  }

  /// Calcula o valor máximo do eixo Y
  double _calculateMaxY() {
    if (chartData.maxValue != null) {
      return chartData.maxValue!;
    }

    // Encontrar o valor máximo nos dados
    double maxValue = 0;
    for (final point in chartData.dataPoints) {
      if (point.value > maxValue) {
        maxValue = point.value;
      }
    }

    // Adicionar margem de 20% para melhor visualização
    return maxValue * 1.2;
  }

  /// Configuração de interação com barras
  fl.BarTouchData _buildBarTouchData() {
    return fl.BarTouchData(
      enabled: true,
      touchTooltipData: fl.BarTouchTooltipData(
        getTooltipColor: (group) => const Color(0xFF2C2C2C),
        tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        tooltipMargin: 8,
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          final dataPoint = chartData.dataPoints[groupIndex];
          return fl.BarTooltipItem(
            '${dataPoint.label}\n${dataPoint.value.toInt()}',
            const TextStyle(
              color: Color(0xFFFFFFFF),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          );
        },
      ),
    );
  }

  /// Configuração dos títulos (labels) dos eixos
  fl.FlTitlesData _buildTitlesData() {
    return fl.FlTitlesData(
      show: true,
      // Labels no topo das barras (valores)
      topTitles: fl.AxisTitles(
        sideTitles: fl.SideTitles(
          showTitles: true,
          reservedSize: 30,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= chartData.dataPoints.length) {
              return const SizedBox.shrink();
            }

            final dataValue = chartData.dataPoints[index].value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                dataValue.toInt().toString(),
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          },
        ),
      ),
      // Labels na parte inferior (nomes das disciplinas)
      bottomTitles: fl.AxisTitles(
        sideTitles: fl.SideTitles(
          showTitles: true,
          reservedSize: 60,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= chartData.dataPoints.length) {
              return const SizedBox.shrink();
            }

            final label = chartData.dataPoints[index].label;

            // Truncar nomes muito longos
            final displayLabel = label.length > 20
                ? '${label.substring(0, 20)}...'
                : label;

            return SizedBox(
              width: 80,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  displayLabel,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
        ),
      ),
      leftTitles: const fl.AxisTitles(
        sideTitles: fl.SideTitles(showTitles: false),
      ),
      rightTitles: const fl.AxisTitles(
        sideTitles: fl.SideTitles(showTitles: false),
      ),
    );
  }

  /// Constrói os grupos de barras
  List<fl.BarChartGroupData> _buildBarGroups() {
    return chartData.dataPoints.asMap().entries.map((entry) {
      final index = entry.key;
      final dataPoint = entry.value;

      // Usar cor customizada do dataPoint ou cor primária padrão
      final barColor = dataPoint.color ?? primaryColor;
      final accentColor = ColorUtils.lighten(barColor, 0.15);

      return fl.BarChartGroupData(
        x: index,
        barRods: [
          fl.BarChartRodData(
            toY: dataPoint.value,
            gradient: LinearGradient(
              colors: [barColor, accentColor],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 40,
            borderRadius: BorderRadius.circular(8),
            backDrawRodData: fl.BackgroundBarChartRodData(
              show: false,
            ),
            rodStackItems: [],
          ),
        ],
        showingTooltipIndicators: [],
      );
    }).toList();
  }
}
