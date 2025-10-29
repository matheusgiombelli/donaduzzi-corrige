import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/network/dio_client.dart';
import 'package:donaduzzi_corrige/features/questoes/exceptions/disciplina_exception.dart';
import 'package:donaduzzi_corrige/features/questoes/models/disciplina.dart';

/// Service para operações HTTP relacionadas a disciplinas.
class DisciplinaService {
  final Dio _dio;

  DisciplinaService(this._dio);

  /// Lista todas as disciplinas do usuário logado.
  Future<List<Disciplina>> getDisciplinas() async {
    try {
      final response = await _dio.get('/api/disciplinas');

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw DisciplinaException('Resposta vazia do servidor');
        }

        if (response.data is! List) {
          throw DisciplinaException('Formato de resposta inválido do servidor');
        }

        final list = response.data as List;
        return list
            .map((json) => Disciplina.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw DisciplinaException(
        'Erro ao buscar disciplinas. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw DisciplinaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao buscar disciplinas'
          : 'Erro ao buscar disciplinas';

      throw DisciplinaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is DisciplinaException) rethrow;
      throw DisciplinaException('Erro inesperado ao buscar disciplinas: $e');
    }
  }

  /// Cria uma nova disciplina vinculada ao usuário logado.
  Future<Disciplina> createDisciplina(String nome) async {
    try {
      final response = await _dio.post(
        '/api/disciplinas',
        data: {'nome': nome},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data == null) {
          throw DisciplinaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw DisciplinaException('Formato de resposta inválido do servidor');
        }

        return Disciplina.fromJson(response.data as Map<String, dynamic>);
      }

      throw DisciplinaException(
        'Erro ao criar disciplina. Código: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw DisciplinaException(
          'Não autorizado. Faça login novamente.',
          statusCode: 401,
        );
      }

      final errorMessage = e.response?.data is Map
          ? e.response?.data['detail'] ?? 'Erro ao criar disciplina'
          : 'Erro ao criar disciplina';

      throw DisciplinaException(
        errorMessage,
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is DisciplinaException) rethrow;
      throw DisciplinaException('Erro inesperado ao criar disciplina: $e');
    }
  }
}

/// Provider para DisciplinaService.
final disciplinaServiceProvider = Provider<DisciplinaService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return DisciplinaService(dio);
});
