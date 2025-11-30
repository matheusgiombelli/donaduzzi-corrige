import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/network/dio_client.dart';
import 'package:donaduzzi_corrige/features/home/exceptions/home_exception.dart';
import 'package:donaduzzi_corrige/features/home/models/chart_data.dart';
import 'package:donaduzzi_corrige/features/home/models/statistics.dart';

/// Service para buscar dados de estatísticas do dashboard
class StatisticsService {
  final Dio _dio;

  StatisticsService(this._dio);

  /// Busca estatísticas de provas por disciplina do professor logado.
  ///
  /// Consome o endpoint /api/statistics/provas-por-disciplina
  /// e transforma a resposta no formato esperado pelos models.
  Future<ProvasPorMateriaStats> getProvasPorMateria() async {
    try {
      final response = await _dio.get('/api/statistics/provas-por-disciplina');

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw HomeException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw HomeException('Formato de resposta inválido do servidor');
        }

        final data = response.data as Map<String, dynamic>;

        // Validar estrutura da resposta
        if (!data.containsKey('titulo') || data['titulo'] == null) {
          throw HomeException('Campo titulo não encontrado na resposta');
        }

        if (!data.containsKey('items') || data['items'] == null) {
          throw HomeException('Campo items não encontrado na resposta');
        }

        if (!data.containsKey('total_geral') || data['total_geral'] == null) {
          throw HomeException('Campo total_geral não encontrado na resposta');
        }

        if (data['items'] is! List) {
          throw HomeException('Campo items não é uma lista válida');
        }

        // Transformar resposta do backend no formato esperado pelos models
        final titulo = data['titulo'] as String;
        final items = data['items'] as List;
        final totalGeral = data['total_geral'] as int;

        // Converter items em data_points
        final dataPoints = items.map((item) {
          if (item is! Map<String, dynamic>) {
            throw HomeException('Item inválido na lista de estatísticas');
          }

          if (!item.containsKey('disciplina_nome') ||
              item['disciplina_nome'] == null) {
            throw HomeException('Campo disciplina_nome não encontrado');
          }

          if (!item.containsKey('total_provas') ||
              item['total_provas'] == null) {
            throw HomeException('Campo total_provas não encontrado');
          }

          return ChartDataPoint(
            label: item['disciplina_nome'] as String,
            value: (item['total_provas'] as int).toDouble(),
          );
        }).toList();

        // Montar resposta no formato esperado
        final chartData = BarChartData(
          title: titulo,
          dataPoints: dataPoints,
        );

        return ProvasPorMateriaStats(
          chartData: chartData,
          totalProvas: totalGeral,
          lastUpdated: DateTime.now(),
        );
      }

      throw HomeException(
        'Erro ao buscar estatísticas. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw HomeException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      // Tentar extrair mensagem de erro do backend
      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar estatísticas'
          : 'Erro ao buscar estatísticas';

      throw HomeException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is HomeException) rethrow;
      throw HomeException('Erro inesperado ao buscar estatísticas: $e');
    }
  }

}

/// Provider para o StatisticsService
final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return StatisticsService(dio);
});
