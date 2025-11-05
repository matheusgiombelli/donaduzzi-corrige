import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/network/dio_client.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/turma_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/models/turma.dart';

/// Service para operações HTTP relacionadas a turmas.
class TurmaService {
  final Dio _dio;

  TurmaService(this._dio);

  /// Lista todas as turmas do usuário logado.
  Future<List<Turma>> getTurmas() async {
    try {
      final response = await _dio.get('/api/turmas');

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw TurmaException('Resposta vazia do servidor');
        }

        if (response.data is! List) {
          throw TurmaException('Formato de resposta inválido do servidor');
        }

        final list = response.data as List;
        return list.map((json) => Turma.fromJson(json as Map<String, dynamic>)).toList();
      }

      throw TurmaException(
        'Erro ao buscar turmas. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw TurmaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      // Tentar extrair mensagem de erro do backend
      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar turmas'
          : 'Erro ao buscar turmas';

      throw TurmaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is TurmaException) rethrow;
      throw TurmaException('Erro inesperado ao buscar turmas: $e');
    }
  }

  /// Lista turmas de uma disciplina específica.
  ///
  /// Parâmetros:
  /// - [disciplinaId]: ID da disciplina para filtrar
  Future<List<Turma>> getTurmasPorDisciplina(int disciplinaId) async {
    try {
      final response = await _dio.get('/api/turmas/disciplina/$disciplinaId');

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw TurmaException('Resposta vazia do servidor');
        }

        if (response.data is! List) {
          throw TurmaException('Formato de resposta inválido do servidor');
        }

        final list = response.data as List;
        return list.map((json) => Turma.fromJson(json as Map<String, dynamic>)).toList();
      }

      throw TurmaException(
        'Erro ao buscar turmas. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw TurmaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      if (e.response?.statusCode == 404) {
        throw TurmaException(
          'Disciplina não encontrada',
          statusCode: 404,
        );
      }

      if (e.response?.statusCode == 403) {
        throw TurmaException(
          'Você não tem permissão para acessar turmas desta disciplina',
          statusCode: 403,
        );
      }

      // Tentar extrair mensagem de erro do backend
      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar turmas'
          : 'Erro ao buscar turmas';

      throw TurmaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is TurmaException) rethrow;
      throw TurmaException('Erro inesperado ao buscar turmas: $e');
    }
  }

  /// Busca uma turma específica por ID.
  Future<Turma> getTurmaById(int id) async {
    try {
      final response = await _dio.get('/api/turmas/$id');

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw TurmaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw TurmaException('Formato de resposta inválido do servidor');
        }

        return Turma.fromJson(response.data as Map<String, dynamic>);
      }

      throw TurmaException(
        'Erro ao buscar turma. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw TurmaException('Turma não encontrada', statusCode: 404);
      }

      if (e.response?.statusCode == 401) {
        throw TurmaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      if (e.response?.statusCode == 403) {
        throw TurmaException(
          'Você não tem permissão para acessar esta turma',
          statusCode: 403,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar turma'
          : 'Erro ao buscar turma';

      throw TurmaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is TurmaException) rethrow;
      throw TurmaException('Erro inesperado ao buscar turma: $e');
    }
  }

  /// Cria uma nova turma.
  ///
  /// Parâmetros:
  /// - [nome]: Nome da turma
  /// - [ano]: Ano da turma
  /// - [semestre]: Semestre (1 ou 2)
  /// - [disciplinaId]: ID da disciplina
  Future<Turma> createTurma({
    required String nome,
    required int ano,
    required int semestre,
    required int disciplinaId,
  }) async {
    try {
      final data = {
        'nome': nome,
        'ano': ano,
        'semestre': semestre,
        'disciplina_id': disciplinaId,
        'ativo': true,
      };

      final response = await _dio.post('/api/turmas', data: data);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data == null) {
          throw TurmaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw TurmaException('Formato de resposta inválido do servidor');
        }

        return Turma.fromJson(response.data as Map<String, dynamic>);
      }

      throw TurmaException(
        'Erro ao criar turma. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw TurmaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      if (e.response?.statusCode == 404) {
        throw TurmaException(
          'Disciplina não encontrada',
          statusCode: 404,
        );
      }

      if (e.response?.statusCode == 403) {
        throw TurmaException(
          'Você não tem permissão para criar turmas nesta disciplina',
          statusCode: 403,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao criar turma'
          : 'Erro ao criar turma';

      throw TurmaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is TurmaException) rethrow;
      throw TurmaException('Erro inesperado ao criar turma: $e');
    }
  }
}

/// Provider para TurmaService.
final turmaServiceProvider = Provider<TurmaService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return TurmaService(dio);
});
