import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/network/dio_client.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/questao_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';
import 'package:donaduzzi_corrige/features/questoes/models/questao_statistics.dart';

/// Service para operações HTTP relacionadas a questões.
class QuestaoService {
  final Dio _dio;

  QuestaoService(this._dio);

  /// Lista questões com filtros opcionais.
  ///
  /// Parâmetros:
  /// - [disciplinaId]: Filtrar por disciplina
  /// - [tipoQuestao]: Filtrar por tipo (multipla_escolha, dissertativa)
  /// - [nivelPeso]: Filtrar por peso (baixo, medio, alto)
  /// - [skip]: Número de registros para pular (paginação)
  /// - [limit]: Limite de registros a retornar
  Future<List<Questao>> getQuestoes({
    int? disciplinaId,
    TipoQuestao? tipoQuestao,
    NivelPeso? nivelPeso,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };

      if (disciplinaId != null) {
        queryParams['disciplina_id'] = disciplinaId;
      }
      if (tipoQuestao != null) {
        queryParams['tipo_questao'] = tipoQuestao.value;
      }
      if (nivelPeso != null) {
        queryParams['nivel_peso'] = nivelPeso.value;
      }

      final response = await _dio.get(
        '/api/questoes',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw QuestaoException('Resposta vazia do servidor');
        }

        if (response.data is! List) {
          throw QuestaoException('Formato de resposta inválido do servidor');
        }

        final list = response.data as List;
        return list.map((json) => Questao.fromJson(json as Map<String, dynamic>)).toList();
      }

      throw QuestaoException(
        'Erro ao buscar questões. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw QuestaoException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      // Tentar extrair mensagem de erro do backend
      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar questões'
          : 'Erro ao buscar questões';

      throw QuestaoException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is QuestaoException) rethrow;
      throw QuestaoException('Erro inesperado ao buscar questões: $e');
    }
  }

  /// Busca uma questão específica por ID.
  Future<Questao> getQuestaoById(int id) async {
    try {
      final response = await _dio.get('/api/questoes/$id');

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw QuestaoException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw QuestaoException('Formato de resposta inválido do servidor');
        }

        return Questao.fromJson(response.data as Map<String, dynamic>);
      }

      throw QuestaoException(
        'Erro ao buscar questão. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuestaoException('Questão não encontrada', statusCode: 404);
      }

      if (e.response?.statusCode == 401) {
        throw QuestaoException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar questão'
          : 'Erro ao buscar questão';

      throw QuestaoException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is QuestaoException) rethrow;
      throw QuestaoException('Erro inesperado ao buscar questão: $e');
    }
  }

  /// Cria uma nova questão.
  ///
  /// Parâmetros:
  /// - [titulo]: Título da questão
  /// - [enunciado]: Enunciado da questão
  /// - [disciplinaId]: ID da disciplina
  /// - [tipoQuestao]: Tipo (multipla_escolha ou dissertativa)
  /// - [nivelPeso]: Peso (baixo, medio ou alto)
  /// - [imagemUrl]: URL da imagem (opcional)
  /// - [numeroLinhas]: Número de linhas para questões dissertativas (opcional)
  /// - [alternativas]: Lista de alternativas (obrigatório para múltipla escolha)
  Future<Questao> createQuestao({
    required String titulo,
    required String enunciado,
    required int disciplinaId,
    TipoQuestao tipoQuestao = TipoQuestao.multiplaEscolha,
    NivelPeso nivelPeso = NivelPeso.baixo,
    String? imagemUrl,
    int? numeroLinhas,
    List<Map<String, dynamic>>? alternativas,
  }) async {
    try {
      final data = {
        'titulo': titulo,
        'enunciado': enunciado,
        'disciplina_id': disciplinaId,
        'tipo_questao': tipoQuestao.value,
        'nivel_peso': nivelPeso.value,
        if (imagemUrl != null) 'imagem_url': imagemUrl,
        if (numeroLinhas != null) 'numero_linhas': numeroLinhas,
        if (alternativas != null) 'alternativas': alternativas,
      };

      final response = await _dio.post('/api/questoes', data: data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data == null) {
          throw QuestaoException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw QuestaoException('Formato de resposta inválido do servidor');
        }

        return Questao.fromJson(response.data as Map<String, dynamic>);
      }

      throw QuestaoException(
        'Erro ao criar questão. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw QuestaoException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      if (e.response?.statusCode == 404) {
        throw QuestaoException(
          'Disciplina não encontrada',
          statusCode: 404,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao criar questão'
          : 'Erro ao criar questão';

      throw QuestaoException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is QuestaoException) rethrow;
      throw QuestaoException('Erro inesperado ao criar questão: $e');
    }
  }

  /// Busca estatísticas de questões de uma disciplina.
  Future<QuestaoEstatisticas> getEstatisticasPorDisciplina(int disciplinaId) async {
    try {
      final response = await _dio.get(
        '/api/questoes/disciplina/$disciplinaId/estatisticas',
      );

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw QuestaoException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw QuestaoException('Formato de resposta inválido do servidor');
        }

        return QuestaoEstatisticas.fromJson(response.data as Map<String, dynamic>);
      }

      throw QuestaoException(
        'Erro ao buscar estatísticas. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw QuestaoException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      if (e.response?.statusCode == 404) {
        throw QuestaoException(
          'Disciplina não encontrada',
          statusCode: 404,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar estatísticas'
          : 'Erro ao buscar estatísticas';

      throw QuestaoException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is QuestaoException) rethrow;
      throw QuestaoException('Erro inesperado ao buscar estatísticas: $e');
    }
  }
}

/// Provider para QuestaoService.
final questaoServiceProvider = Provider<QuestaoService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return QuestaoService(dio);
});
