import 'package:dio/dio.dart';
import 'package:donaduzzi_corrige/features/home/models/statistics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:donaduzzi_corrige/core/network/dio_client.dart';

/// Service para buscar dados de estatísticas do dashboard
class StatisticsService {
  final Dio _dio;

  StatisticsService(this._dio);

  /// Busca estatísticas de provas por matéria
  /// TODO: Substituir dados mock por chamada real da API quando o endpoint estiver disponível
  Future<ProvasPorMateriaStats> getProvasPorMateria() async {
    // Simular delay de rede
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // DADOS MOCK - Substituir por chamada real da API no futuro:
      // final response = await _dio.get('/api/statistics/provas-por-materia');
      // return ProvasPorMateriaStats.fromJson(response.data);

      // Dados mock que simulam a resposta da API
      final Map<String, dynamic> mockResponse = {
        'chart_data': {
          'title': 'Provas por Matéria',
          'data_points': [
            {'label': 'Matéria A', 'value': 3},
            {'label': 'Matéria B', 'value': 7},
            {'label': 'Matéria C', 'value': 11},
            {'label': 'Matéria D', 'value': 5},
          ],
        },
        'total_provas': 26,
        'last_updated': DateTime.now().toIso8601String(),
      };

      // Validar resposta mock antes de parsear
      if (mockResponse['chart_data'] == null) {
        throw Exception('Resposta vazia do servidor');
      }

      if (mockResponse['chart_data'] is! Map<String, dynamic>) {
        throw Exception('Formato de resposta inválido do servidor');
      }

      return ProvasPorMateriaStats.fromJson(mockResponse);
    } on DioException catch (e) {
      // Tratamento de erros HTTP
      if (e.response != null) {
        throw Exception(
            'Erro ao buscar estatísticas. Código: ${e.response!.statusCode}');
      } else {
        throw Exception('Erro de conexão ao buscar estatísticas');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Busca estatísticas gerais do dashboard
  /// TODO: Substituir dados mock por chamada real da API quando o endpoint estiver disponível
  Future<DashboardStatistics> getDashboardStatistics() async {
    // Simular delay de rede
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      // DADOS MOCK - Substituir por chamada real da API no futuro:
      // final response = await _dio.get('/api/statistics/dashboard');
      // return DashboardStatistics.fromJson(response.data);

      // Buscar dados de provas por matéria
      final provasPorMateria = await getProvasPorMateria();

      // Dados mock que simulam a resposta da API
      final Map<String, dynamic> mockResponse = {
        'provas_por_materia': provasPorMateria.toJson(),
        'total_alunos': 150,
        'total_disciplinas': 4,
      };

      // Validar resposta mock antes de parsear
      if (mockResponse.isEmpty) {
        throw Exception('Resposta vazia do servidor');
      }

      return DashboardStatistics.fromJson(mockResponse);
    } on DioException catch (e) {
      // Tratamento de erros HTTP
      if (e.response != null) {
        throw Exception(
            'Erro ao buscar estatísticas do dashboard. Código: ${e.response!.statusCode}');
      } else {
        throw Exception('Erro de conexão ao buscar estatísticas do dashboard');
      }
    } catch (e) {
      rethrow;
    }
  }
}

/// Provider para o StatisticsService
final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return StatisticsService(dio);
});
