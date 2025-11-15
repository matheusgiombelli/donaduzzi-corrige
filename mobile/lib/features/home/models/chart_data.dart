import 'package:flutter/cupertino.dart';

/// Model genérico para representar um ponto de dados em um gráfico
class ChartDataPoint {
  final String label;
  final double value;
  final Color? color;

  const ChartDataPoint({
    required this.label,
    required this.value,
    this.color,
  });

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('label') || json['label'] == null) {
        throw Exception('Campo label não encontrado ou é null');
      }

      if (!json.containsKey('value') || json['value'] == null) {
        throw Exception('Campo value não encontrado ou é null');
      }

      // Validar tipos
      if (json['label'] is! String) {
        throw Exception('Campo label não é uma String válida');
      }

      // Converter value para double (pode vir como int ou double)
      final dynamic valueRaw = json['value'];
      final double value;
      if (valueRaw is int) {
        value = valueRaw.toDouble();
      } else if (valueRaw is double) {
        value = valueRaw;
      } else {
        throw Exception('Campo value não é um número válido');
      }

      return ChartDataPoint(
        label: json['label'] as String,
        value: value,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
    };
  }

  @override
  String toString() {
    return 'ChartDataPoint(label: $label, value: $value, color: $color)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ChartDataPoint &&
        other.label == label &&
        other.value == value &&
        other.color == color;
  }

  @override
  int get hashCode {
    return Object.hash(label, value, color);
  }
}

/// Model para dados de gráfico de barras
class BarChartData {
  final String title;
  final List<ChartDataPoint> dataPoints;
  final List<ChartLegendItem>? legends;
  final double? maxValue;

  const BarChartData({
    required this.title,
    required this.dataPoints,
    this.legends,
    this.maxValue,
  });

  factory BarChartData.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('title') || json['title'] == null) {
        throw Exception('Campo title não encontrado ou é null');
      }

      if (!json.containsKey('data_points') || json['data_points'] == null) {
        throw Exception('Campo data_points não encontrado ou é null');
      }

      // Validar tipos
      if (json['title'] is! String) {
        throw Exception('Campo title não é uma String válida');
      }

      if (json['data_points'] is! List) {
        throw Exception('Campo data_points não é uma Lista válida');
      }

      // Parsear data points
      final dataPointsList = json['data_points'] as List;
      final List<ChartDataPoint> dataPoints = dataPointsList
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw Exception('Item de data_points não é um objeto válido');
            }
            return ChartDataPoint.fromJson(item);
          })
          .toList();

      // Parsear legends (opcional)
      List<ChartLegendItem>? legends;
      if (json.containsKey('legends') && json['legends'] != null) {
        if (json['legends'] is! List) {
          throw Exception('Campo legends não é uma Lista válida');
        }
        final legendsList = json['legends'] as List;
        legends = legendsList
            .map((item) {
              if (item is! Map<String, dynamic>) {
                throw Exception('Item de legends não é um objeto válido');
              }
              return ChartLegendItem.fromJson(item);
            })
            .toList();
      }

      // Parsear max_value (opcional)
      double? maxValue;
      if (json.containsKey('max_value') && json['max_value'] != null) {
        final dynamic maxValueRaw = json['max_value'];
        if (maxValueRaw is int) {
          maxValue = maxValueRaw.toDouble();
        } else if (maxValueRaw is double) {
          maxValue = maxValueRaw;
        } else {
          throw Exception('Campo max_value não é um número válido');
        }
      }

      return BarChartData(
        title: json['title'] as String,
        dataPoints: dataPoints,
        legends: legends,
        maxValue: maxValue,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'data_points': dataPoints.map((dp) => dp.toJson()).toList(),
      if (legends != null)
        'legends': legends!.map((l) => l.toJson()).toList(),
      if (maxValue != null) 'max_value': maxValue,
    };
  }

  @override
  String toString() {
    return 'BarChartData(title: $title, dataPoints: $dataPoints, legends: $legends, maxValue: $maxValue)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BarChartData &&
        other.title == title &&
        other.dataPoints == dataPoints &&
        other.legends == legends &&
        other.maxValue == maxValue;
  }

  @override
  int get hashCode {
    return Object.hash(title, dataPoints, legends, maxValue);
  }
}

/// Model para itens de legenda do gráfico
class ChartLegendItem {
  final String label;
  final Color color;

  const ChartLegendItem({
    required this.label,
    required this.color,
  });

  factory ChartLegendItem.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('label') || json['label'] == null) {
        throw Exception('Campo label não encontrado ou é null');
      }

      if (!json.containsKey('color') || json['color'] == null) {
        throw Exception('Campo color não encontrado ou é null');
      }

      // Validar tipos
      if (json['label'] is! String) {
        throw Exception('Campo label não é uma String válida');
      }

      if (json['color'] is! String) {
        throw Exception('Campo color não é uma String válida');
      }

      // Parsear cor do formato hex (#RRGGBB)
      final String colorHex = json['color'] as String;
      final Color color = Color(
        int.parse(colorHex.replaceFirst('#', '0xFF')),
      );

      return ChartLegendItem(
        label: json['label'] as String,
        color: color,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    // Converter cor para formato hex (usando toARGB32 em vez de value deprecated)
    final String colorHex =
        '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

    return {
      'label': label,
      'color': colorHex,
    };
  }

  @override
  String toString() {
    return 'ChartLegendItem(label: $label, color: $color)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ChartLegendItem &&
        other.label == label &&
        other.color == color;
  }

  @override
  int get hashCode {
    return Object.hash(label, color);
  }
}
