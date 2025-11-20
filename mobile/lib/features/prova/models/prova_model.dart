import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Model para Prova.
///
/// Representa uma prova do sistema com suas questões associadas.
class Prova {
  final int id;
  final double valorTotal;
  final double pesoMultiplaEscolha;
  final double pesoDissertativa;
  final DateTime dataAplicacao;
  final String disciplinaNome;
  final String turmaNome;
  final List<QuestaoProva> questoes;
  final String? grupoProvaId;
  final int variacaoNumero;
  final int totalVariacoes;

  const Prova({
    required this.id,
    required this.valorTotal,
    required this.pesoMultiplaEscolha,
    required this.pesoDissertativa,
    required this.dataAplicacao,
    required this.disciplinaNome,
    required this.turmaNome,
    this.questoes = const [],
    this.grupoProvaId,
    this.variacaoNumero = 1,
    this.totalVariacoes = 1,
  });

  /// Verifica se esta prova tem variações.
  bool get temVariacoes => totalVariacoes > 1;

  /// Retorna o label da variação (ex: "V1", "V2", "V3").
  String get variacaoLabel => 'V$variacaoNumero';

  /// Converte JSON do backend para objeto Prova.
  factory Prova.fromJson(Map<String, dynamic> json) {
    try {
      // Layer 1: Validate required fields exist and are not null
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('valor_total') || json['valor_total'] == null) {
        throw Exception('Campo valor_total não encontrado ou é null');
      }

      if (!json.containsKey('peso_multipla_escolha') || json['peso_multipla_escolha'] == null) {
        throw Exception('Campo peso_multipla_escolha não encontrado ou é null');
      }

      if (!json.containsKey('peso_dissertativa') || json['peso_dissertativa'] == null) {
        throw Exception('Campo peso_dissertativa não encontrado ou é null');
      }

      if (!json.containsKey('data_aplicacao') || json['data_aplicacao'] == null) {
        throw Exception('Campo data_aplicacao não encontrado ou é null');
      }

      if (!json.containsKey('disciplina_nome') || json['disciplina_nome'] == null) {
        throw Exception('Campo disciplina_nome não encontrado ou é null');
      }

      if (!json.containsKey('turma_nome') || json['turma_nome'] == null) {
        throw Exception('Campo turma_nome não encontrado ou é null');
      }

      // Campos opcionais de variação (com valores padrão)
      final grupoProvaId = json['grupo_prova_id'] as String?;
      final variacaoNumero = (json['variacao_numero'] as int?) ?? 1;
      final totalVariacoes = (json['total_variacoes'] as int?) ?? 1;

      // Layer 2: Parse questoes if present
      List<QuestaoProva> questoes = [];
      if (json.containsKey('questoes') && json['questoes'] != null) {
        if (json['questoes'] is List) {
          questoes = (json['questoes'] as List)
              .map((q) => QuestaoProva.fromJson(q as Map<String, dynamic>))
              .toList();
        }
      }

      // Layer 3: Parse with validated data
      return Prova(
        id: json['id'] as int,
        valorTotal: (json['valor_total'] as num).toDouble(),
        pesoMultiplaEscolha: (json['peso_multipla_escolha'] as num).toDouble(),
        pesoDissertativa: (json['peso_dissertativa'] as num).toDouble(),
        dataAplicacao: DateTime.parse(json['data_aplicacao'] as String),
        disciplinaNome: json['disciplina_nome'] as String,
        turmaNome: json['turma_nome'] as String,
        questoes: questoes,
        grupoProvaId: grupoProvaId,
        variacaoNumero: variacaoNumero,
        totalVariacoes: totalVariacoes,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Converte objeto para JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'valor_total': valorTotal,
      'peso_multipla_escolha': pesoMultiplaEscolha,
      'peso_dissertativa': pesoDissertativa,
      'data_aplicacao': dataAplicacao.toIso8601String(),
      'disciplina_nome': disciplinaNome,
      'turma_nome': turmaNome,
      'questoes': questoes.map((q) => q.toJson()).toList(),
      'grupo_prova_id': grupoProvaId,
      'variacao_numero': variacaoNumero,
      'total_variacoes': totalVariacoes,
    };
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Prova copyWith({
    int? id,
    double? valorTotal,
    double? pesoMultiplaEscolha,
    double? pesoDissertativa,
    DateTime? dataAplicacao,
    String? disciplinaNome,
    String? turmaNome,
    List<QuestaoProva>? questoes,
    String? grupoProvaId,
    int? variacaoNumero,
    int? totalVariacoes,
  }) {
    return Prova(
      id: id ?? this.id,
      valorTotal: valorTotal ?? this.valorTotal,
      pesoMultiplaEscolha: pesoMultiplaEscolha ?? this.pesoMultiplaEscolha,
      pesoDissertativa: pesoDissertativa ?? this.pesoDissertativa,
      dataAplicacao: dataAplicacao ?? this.dataAplicacao,
      disciplinaNome: disciplinaNome ?? this.disciplinaNome,
      turmaNome: turmaNome ?? this.turmaNome,
      questoes: questoes ?? this.questoes,
      grupoProvaId: grupoProvaId ?? this.grupoProvaId,
      variacaoNumero: variacaoNumero ?? this.variacaoNumero,
      totalVariacoes: totalVariacoes ?? this.totalVariacoes,
    );
  }

  /// Exporta a prova como texto formatado.
  String exportarComoTexto() {
    final buffer = StringBuffer();
    buffer.writeln('Prova: $disciplinaNome - $turmaNome - ${_formatarData(dataAplicacao)}');
    buffer.writeln('Valor Total: $valorTotal pontos');
    buffer.writeln('-------------------------------');

    for (var i = 0; i < questoes.length; i++) {
      final questaoProva = questoes[i];
      final questao = questaoProva.questao;
      buffer.writeln(
        '${questaoProva.ordem}. ${questao.titulo} (${questao.tipoLabel}, peso: ${questao.pesoLabel})',
      );
      buffer.writeln(questao.enunciado);

      if (questao.tipoQuestao == TipoQuestao.multiplaEscolha &&
          questao.alternativas.isNotEmpty) {
        for (final alternativa in questao.alternativas) {
          final letra = String.fromCharCode(64 + alternativa.ordem);
          final marcador = alternativa.correta ? '*' : ' ';
          buffer.writeln('  $letra$marcador) ${alternativa.texto}');
        }
      }

      buffer.writeln('');
    }

    return buffer.toString();
  }

  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  @override
  String toString() =>
      'Prova(id: $id, disciplina: $disciplinaNome, turma: $turmaNome, questoes: ${questoes.length}, valorTotal: $valorTotal, variacao: $variacaoLabel/$totalVariacoes)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Prova) return false;
    if (runtimeType != other.runtimeType) return false;

    // Compare all fields including questoes
    bool questoesEqual = questoes.length == other.questoes.length;
    if (questoesEqual) {
      for (int i = 0; i < questoes.length; i++) {
        if (questoes[i] != other.questoes[i]) {
          questoesEqual = false;
          break;
        }
      }
    }

    return id == other.id &&
        valorTotal == other.valorTotal &&
        pesoMultiplaEscolha == other.pesoMultiplaEscolha &&
        pesoDissertativa == other.pesoDissertativa &&
        disciplinaNome == other.disciplinaNome &&
        turmaNome == other.turmaNome &&
        dataAplicacao == other.dataAplicacao &&
        questoesEqual;
  }

  @override
  int get hashCode => Object.hash(
        id,
        valorTotal,
        pesoMultiplaEscolha,
        pesoDissertativa,
        disciplinaNome,
        turmaNome,
        dataAplicacao,
        Object.hashAll(questoes),
      );
}

/// Questão dentro de uma prova com ordem e peso personalizado.
class QuestaoProva {
  final int id;
  final int questaoId;
  final int ordem;
  final String? nivelPesoPersonalizado;
  final Questao questao;

  const QuestaoProva({
    required this.id,
    required this.questaoId,
    required this.ordem,
    this.nivelPesoPersonalizado,
    required this.questao,
  });

  factory QuestaoProva.fromJson(Map<String, dynamic> json) {
    try {
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('questao_id') || json['questao_id'] == null) {
        throw Exception('Campo questao_id não encontrado ou é null');
      }

      if (!json.containsKey('ordem_questao') || json['ordem_questao'] == null) {
        throw Exception('Campo ordem_questao não encontrado ou é null');
      }

      if (!json.containsKey('questao') || json['questao'] == null) {
        throw Exception('Campo questao não encontrado ou é null');
      }

      return QuestaoProva(
        id: json['id'] as int,
        questaoId: json['questao_id'] as int,
        ordem: json['ordem_questao'] as int,
        nivelPesoPersonalizado: json['nivel_peso_personalizado'] as String?,
        questao: Questao.fromJson(json['questao'] as Map<String, dynamic>),
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questao_id': questaoId,
      'ordem_questao': ordem,
      'nivel_peso_personalizado': nivelPesoPersonalizado,
      'questao': questao.toJson(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuestaoProva &&
        other.id == id &&
        other.questaoId == questaoId &&
        other.ordem == ordem &&
        other.questao == questao;
  }

  @override
  int get hashCode => Object.hash(id, questaoId, ordem, questao);
}
