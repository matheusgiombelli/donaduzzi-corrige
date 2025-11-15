import 'package:donaduzzi_corrige/features/home/models/chart_data.dart';

/// Model para estatísticas de provas por matéria
class ProvasPorMateriaStats {
  final BarChartData chartData;
  final int totalProvas;
  final DateTime? lastUpdated;

  const ProvasPorMateriaStats({
    required this.chartData,
    required this.totalProvas,
    this.lastUpdated,
  });

  factory ProvasPorMateriaStats.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('chart_data') || json['chart_data'] == null) {
        throw Exception('Campo chart_data não encontrado ou é null');
      }

      if (!json.containsKey('total_provas') || json['total_provas'] == null) {
        throw Exception('Campo total_provas não encontrado ou é null');
      }

      // Validar tipos
      if (json['chart_data'] is! Map<String, dynamic>) {
        throw Exception('Campo chart_data não é um objeto válido');
      }

      if (json['total_provas'] is! int) {
        throw Exception('Campo total_provas não é um número inteiro válido');
      }

      // Parsear chart_data
      final BarChartData chartData =
          BarChartData.fromJson(json['chart_data'] as Map<String, dynamic>);

      // Parsear last_updated (opcional)
      DateTime? lastUpdated;
      if (json.containsKey('last_updated') && json['last_updated'] != null) {
        if (json['last_updated'] is! String) {
          throw Exception('Campo last_updated não é uma String válida');
        }
        try {
          lastUpdated = DateTime.parse(json['last_updated'] as String);
        } catch (e) {
          throw Exception(
              'Campo last_updated não está em formato de data válido');
        }
      }

      return ProvasPorMateriaStats(
        chartData: chartData,
        totalProvas: json['total_provas'] as int,
        lastUpdated: lastUpdated,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'chart_data': chartData.toJson(),
      'total_provas': totalProvas,
      if (lastUpdated != null) 'last_updated': lastUpdated!.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'ProvasPorMateriaStats(chartData: $chartData, totalProvas: $totalProvas, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProvasPorMateriaStats &&
        other.chartData == chartData &&
        other.totalProvas == totalProvas &&
        other.lastUpdated == lastUpdated;
  }

  @override
  int get hashCode {
    return Object.hash(chartData, totalProvas, lastUpdated);
  }
}

/// Model para estatísticas gerais do dashboard
class DashboardStatistics {
  final ProvasPorMateriaStats provasPorMateria;
  final int totalAlunos;
  final int totalDisciplinas;

  const DashboardStatistics({
    required this.provasPorMateria,
    required this.totalAlunos,
    required this.totalDisciplinas,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('provas_por_materia') ||
          json['provas_por_materia'] == null) {
        throw Exception('Campo provas_por_materia não encontrado ou é null');
      }

      if (!json.containsKey('total_alunos') || json['total_alunos'] == null) {
        throw Exception('Campo total_alunos não encontrado ou é null');
      }

      if (!json.containsKey('total_disciplinas') ||
          json['total_disciplinas'] == null) {
        throw Exception('Campo total_disciplinas não encontrado ou é null');
      }

      // Validar tipos
      if (json['provas_por_materia'] is! Map<String, dynamic>) {
        throw Exception('Campo provas_por_materia não é um objeto válido');
      }

      if (json['total_alunos'] is! int) {
        throw Exception(
            'Campo total_alunos não é um número inteiro válido');
      }

      if (json['total_disciplinas'] is! int) {
        throw Exception(
            'Campo total_disciplinas não é um número inteiro válido');
      }

      // Parsear provas_por_materia
      final ProvasPorMateriaStats provasPorMateria =
          ProvasPorMateriaStats.fromJson(
              json['provas_por_materia'] as Map<String, dynamic>);

      return DashboardStatistics(
        provasPorMateria: provasPorMateria,
        totalAlunos: json['total_alunos'] as int,
        totalDisciplinas: json['total_disciplinas'] as int,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'provas_por_materia': provasPorMateria.toJson(),
      'total_alunos': totalAlunos,
      'total_disciplinas': totalDisciplinas,
    };
  }

  @override
  String toString() {
    return 'DashboardStatistics(provasPorMateria: $provasPorMateria, totalAlunos: $totalAlunos, totalDisciplinas: $totalDisciplinas)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DashboardStatistics &&
        other.provasPorMateria == provasPorMateria &&
        other.totalAlunos == totalAlunos &&
        other.totalDisciplinas == totalDisciplinas;
  }

  @override
  int get hashCode {
    return Object.hash(provasPorMateria, totalAlunos, totalDisciplinas);
  }
}
