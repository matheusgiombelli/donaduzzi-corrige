import 'package:dio/dio.dart';

import 'package:donaduzzi_corrige/features/prova/models/prova_model.dart';

/// Exceção customizada para operações de provas.
class ProvaException implements Exception {
  final String message;
  final int? statusCode;

  ProvaException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Service para operações HTTP relacionadas a provas.
class ProvaService {
  final Dio _dio;

  ProvaService(this._dio);

  /// Lista todas as provas.
  ///
  /// Parâmetros:
  /// - [turmaId]: Filtrar por turma
  /// - [grupoProvaId]: Buscar todas as variações de um grupo específico
  /// - [skip]: Número de registros para pular (paginação)
  /// - [limit]: Limite de registros a retornar
  Future<List<Prova>> getProvas({
    int? turmaId,
    String? grupoProvaId,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };

      if (turmaId != null) {
        queryParams['turma_id'] = turmaId;
      }

      if (grupoProvaId != null) {
        queryParams['grupo_prova_id'] = grupoProvaId;
      }

      final response = await _dio.get(
        '/api/provas',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        // Validação multi-layer
        if (response.data == null) {
          throw ProvaException('Resposta vazia do servidor');
        }

        if (response.data is! List) {
          throw ProvaException('Formato de resposta inválido do servidor');
        }

        final list = response.data as List;
        return list.map((json) => Prova.fromJson(json as Map<String, dynamic>)).toList();
      }

      throw ProvaException(
        'Erro ao buscar provas',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro de conexão com o servidor',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Busca uma prova específica por ID.
  Future<Prova> getProvaPorId(int id) async {
    try {
      final response = await _dio.get('/api/provas/$id');

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw ProvaException('Prova não encontrada');
        }

        if (response.data is! Map<String, dynamic>) {
          throw ProvaException('Formato de resposta inválido do servidor');
        }

        return Prova.fromJson(response.data as Map<String, dynamic>);
      }

      throw ProvaException(
        'Erro ao buscar prova',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Prova não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro de conexão com o servidor',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Cria uma nova prova.
  Future<Prova> criarProva(ProvaCreate data) async {
    try {
      final response = await _dio.post(
        '/api/provas',
        data: data.toJson(),
      );

      if (response.statusCode == 201) {
        if (response.data == null) {
          throw ProvaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw ProvaException('Formato de resposta inválido do servidor');
        }

        return Prova.fromJson(response.data as Map<String, dynamic>);
      }

      throw ProvaException(
        'Erro ao criar prova',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao criar prova',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Atualiza uma prova existente.
  Future<Prova> atualizarProva(int id, ProvaUpdate data) async {
    try {
      final response = await _dio.put(
        '/api/provas/$id',
        data: data.toJson(),
      );

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw ProvaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw ProvaException('Formato de resposta inválido do servidor');
        }

        return Prova.fromJson(response.data as Map<String, dynamic>);
      }

      throw ProvaException(
        'Erro ao atualizar prova',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Prova não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao atualizar prova',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Deleta uma prova.
  Future<void> deletarProva(int id) async {
    try {
      final response = await _dio.delete('/api/provas/$id');

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      }

      throw ProvaException(
        'Erro ao deletar prova',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Prova não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao deletar prova',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Busca cálculo detalhado de uma prova.
  ///
  /// Retorna valores brutos, total bruto possível e fator de normalização.
  Future<ProvaCalculo> getCalculoProva(int provaId) async {
    try {
      final response = await _dio.get('/api/provas/$provaId/calculo');

      if (response.statusCode == 200) {
        if (response.data == null) {
          throw ProvaException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw ProvaException('Formato de resposta inválido do servidor');
        }

        return ProvaCalculo.fromJson(response.data as Map<String, dynamic>);
      }

      throw ProvaException(
        'Erro ao buscar cálculo da prova',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Prova não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao buscar cálculo da prova',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Adiciona uma questão a uma prova existente.
  Future<void> adicionarQuestao(int provaId, QuestaoProvaCreate questao) async {
    try {
      final response = await _dio.post(
        '/api/provas/$provaId/questoes',
        data: questao.toJson(),
      );

      if (response.statusCode == 201) {
        return;
      }

      throw ProvaException(
        'Erro ao adicionar questão',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao adicionar questão',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Remove uma questão de uma prova.
  Future<void> removerQuestao(int provaId, int questaoProvaId) async {
    try {
      final response = await _dio.delete(
        '/api/provas/$provaId/questoes/$questaoProvaId',
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        return;
      }

      throw ProvaException(
        'Erro ao remover questão',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Questão não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao remover questão',
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Atualiza ordem ou nível de uma questão na prova.
  Future<void> atualizarQuestao(
    int provaId,
    int questaoProvaId,
    QuestaoProvaUpdate data,
  ) async {
    try {
      final response = await _dio.put(
        '/api/provas/$provaId/questoes/$questaoProvaId',
        data: data.toJson(),
      );

      if (response.statusCode == 200) {
        return;
      }

      throw ProvaException(
        'Erro ao atualizar questão',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw ProvaException('Questão não encontrada', statusCode: 404);
      }

      throw ProvaException(
        e.response?.data?['detail'] ?? 'Erro ao atualizar questão',
        statusCode: e.response?.statusCode,
      );
    }
  }
}

/// DTO para criar uma prova.
/// Todas as provas sempre valem 10 pontos (normalizado).
class ProvaCreate {
  final DateTime dataAplicacao;
  final int turmaId;
  final List<QuestaoProvaCreate> questoes;
  final int numeroVariacoes;

  const ProvaCreate({
    required this.dataAplicacao,
    required this.turmaId,
    required this.questoes,
    this.numeroVariacoes = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'data_aplicacao': dataAplicacao.toIso8601String().split('T').first,
      'turma_id': turmaId,
      'questoes': questoes.map((q) => q.toJson()).toList(),
      'numero_variacoes': numeroVariacoes,
    };
  }
}

/// DTO para questão dentro da criação de prova.
class QuestaoProvaCreate {
  final int questaoId;
  final int ordemQuestao;
  final String? nivelPesoPersonalizado;

  const QuestaoProvaCreate({
    required this.questaoId,
    required this.ordemQuestao,
    this.nivelPesoPersonalizado,
  });

  Map<String, dynamic> toJson() {
    return {
      'questao_id': questaoId,
      'ordem_questao': ordemQuestao,
      if (nivelPesoPersonalizado != null)
        'nivel_peso_personalizado': nivelPesoPersonalizado,
    };
  }
}

/// DTO para atualizar uma prova.
class ProvaUpdate {
  final DateTime? dataAplicacao;

  const ProvaUpdate({
    this.dataAplicacao,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (dataAplicacao != null) {
      map['data_aplicacao'] = dataAplicacao!.toIso8601String().split('T').first;
    }

    return map;
  }
}

/// DTO para atualizar uma questão em uma prova.
class QuestaoProvaUpdate {
  final int? ordemQuestao;
  final String? nivelPesoPersonalizado;

  const QuestaoProvaUpdate({
    this.ordemQuestao,
    this.nivelPesoPersonalizado,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (ordemQuestao != null) map['ordem_questao'] = ordemQuestao;
    if (nivelPesoPersonalizado != null) {
      map['nivel_peso_personalizado'] = nivelPesoPersonalizado;
    }

    return map;
  }
}
