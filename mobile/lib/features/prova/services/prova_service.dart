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
  /// - [skip]: Número de registros para pular (paginação)
  /// - [limit]: Limite de registros a retornar
  Future<List<Prova>> getProvas({
    int? turmaId,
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
}

/// DTO para criar uma prova.
class ProvaCreate {
  final double valorTotal;
  final double pesoMultiplaEscolha;
  final double pesoDissertativa;
  final DateTime dataAplicacao;
  final int turmaId;
  final List<QuestaoProvaCreate> questoes;
  final int numeroVariacoes;

  const ProvaCreate({
    required this.valorTotal,
    required this.pesoMultiplaEscolha,
    required this.pesoDissertativa,
    required this.dataAplicacao,
    required this.turmaId,
    required this.questoes,
    this.numeroVariacoes = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'valor_total': valorTotal,
      'peso_multipla_escolha': pesoMultiplaEscolha,
      'peso_dissertativa': pesoDissertativa,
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
  final double? valorTotal;
  final double? pesoMultiplaEscolha;
  final double? pesoDissertativa;
  final DateTime? dataAplicacao;

  const ProvaUpdate({
    this.valorTotal,
    this.pesoMultiplaEscolha,
    this.pesoDissertativa,
    this.dataAplicacao,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (valorTotal != null) map['valor_total'] = valorTotal;
    if (pesoMultiplaEscolha != null) map['peso_multipla_escolha'] = pesoMultiplaEscolha;
    if (pesoDissertativa != null) map['peso_dissertativa'] = pesoDissertativa;
    if (dataAplicacao != null) {
      map['data_aplicacao'] = dataAplicacao!.toIso8601String().split('T').first;
    }

    return map;
  }
}
