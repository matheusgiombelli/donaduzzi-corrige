import 'package:flutter/cupertino.dart';
import 'package:donaduzzi_corrige/features/home/models/chart_data.dart';

/// Estatísticas de questões por tipo
class QuestaoTipoStats {
  final int multiplaEscolha;
  final int dissertativa;

  const QuestaoTipoStats({
    required this.multiplaEscolha,
    required this.dissertativa,
  });

  factory QuestaoTipoStats.fromJson(Map<String, dynamic> json) {
    return QuestaoTipoStats(
      multiplaEscolha: json['multipla_escolha'] as int? ?? 0,
      dissertativa: json['dissertativa'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'multipla_escolha': multiplaEscolha,
      'dissertativa': dissertativa,
    };
  }

  /// Converte para dados de gráfico de barras
  BarChartData toChartData() {
    return BarChartData(
      title: 'Questões por Tipo',
      dataPoints: [
        ChartDataPoint(
          label: 'Múltipla\nEscolha',
          value: multiplaEscolha.toDouble(),
          color: const Color(0xFF4CAF50), // Verde
        ),
        ChartDataPoint(
          label: 'Dissertativa',
          value: dissertativa.toDouble(),
          color: const Color(0xFF2196F3), // Azul
        ),
      ],
    );
  }
}

/// Estatísticas de questões por nível de dificuldade
class QuestaoPesoStats {
  final int baixo;
  final int medio;
  final int alto;

  const QuestaoPesoStats({
    required this.baixo,
    required this.medio,
    required this.alto,
  });

  factory QuestaoPesoStats.fromJson(Map<String, dynamic> json) {
    return QuestaoPesoStats(
      baixo: json['baixo'] as int? ?? 0,
      medio: json['medio'] as int? ?? 0,
      alto: json['alto'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'baixo': baixo,
      'medio': medio,
      'alto': alto,
    };
  }

  /// Converte para dados de gráfico de barras
  BarChartData toChartData() {
    return BarChartData(
      title: 'Questões por Dificuldade',
      dataPoints: [
        ChartDataPoint(
          label: 'Baixo',
          value: baixo.toDouble(),
          color: const Color(0xFF4CAF50), // Verde
        ),
        ChartDataPoint(
          label: 'Médio',
          value: medio.toDouble(),
          color: const Color(0xFFFF9800), // Laranja
        ),
        ChartDataPoint(
          label: 'Alto',
          value: alto.toDouble(),
          color: const Color(0xFFF44336), // Vermelho
        ),
      ],
    );
  }
}

/// Estatísticas de questões usadas em provas
class QuestaoUsoStats {
  final int usadas;
  final int naoUsadas;

  const QuestaoUsoStats({
    required this.usadas,
    required this.naoUsadas,
  });

  factory QuestaoUsoStats.fromJson(Map<String, dynamic> json) {
    return QuestaoUsoStats(
      usadas: json['usadas'] as int? ?? 0,
      naoUsadas: json['nao_usadas'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'usadas': usadas,
      'nao_usadas': naoUsadas,
    };
  }

  /// Converte para dados de gráfico de barras
  BarChartData toChartData() {
    return BarChartData(
      title: 'Questões Usadas em Provas',
      dataPoints: [
        ChartDataPoint(
          label: 'Usadas',
          value: usadas.toDouble(),
          color: const Color(0xFF9C27B0), // Roxo
        ),
        ChartDataPoint(
          label: 'Não\nUsadas',
          value: naoUsadas.toDouble(),
          color: const Color(0xFF607D8B), // Cinza azulado
        ),
      ],
    );
  }
}

/// Estatísticas completas de questões de uma disciplina
class QuestaoEstatisticas {
  final int disciplinaId;
  final int totalQuestoes;
  final QuestaoTipoStats porTipo;
  final QuestaoPesoStats porPeso;
  final QuestaoUsoStats porUso;

  const QuestaoEstatisticas({
    required this.disciplinaId,
    required this.totalQuestoes,
    required this.porTipo,
    required this.porPeso,
    required this.porUso,
  });

  factory QuestaoEstatisticas.fromJson(Map<String, dynamic> json) {
    return QuestaoEstatisticas(
      disciplinaId: json['disciplina_id'] as int,
      totalQuestoes: json['total_questoes'] as int? ?? 0,
      porTipo: QuestaoTipoStats.fromJson(
        json['por_tipo'] as Map<String, dynamic>? ?? {},
      ),
      porPeso: QuestaoPesoStats.fromJson(
        json['por_peso'] as Map<String, dynamic>? ?? {},
      ),
      porUso: QuestaoUsoStats.fromJson(
        json['por_uso'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'disciplina_id': disciplinaId,
      'total_questoes': totalQuestoes,
      'por_tipo': porTipo.toJson(),
      'por_peso': porPeso.toJson(),
      'por_uso': porUso.toJson(),
    };
  }

  /// Retorna lista com todos os gráficos
  List<BarChartData> get allCharts => [
        porTipo.toChartData(),
        porPeso.toChartData(),
        porUso.toChartData(),
      ];
}
