import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Model para Prova.
///
/// Representa uma prova do sistema com suas questões associadas.
/// Todas as provas sempre valem 10 pontos (normalizado).
class Prova {
  final int id;
  final DateTime dataAplicacao;
  final String disciplinaNome;
  final String turmaNome;
  final List<QuestaoProva> questoes;
  final String? grupoProvaId;
  final int variacaoNumero;
  final int totalVariacoes;

  const Prova({
    required this.id,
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
    buffer.writeln('Valor Total: 10.00 pontos (normalizado)');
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
      'Prova(id: $id, disciplina: $disciplinaNome, turma: $turmaNome, questoes: ${questoes.length}, variacao: $variacaoLabel/$totalVariacoes)';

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
        disciplinaNome == other.disciplinaNome &&
        turmaNome == other.turmaNome &&
        dataAplicacao == other.dataAplicacao &&
        questoesEqual;
  }

  @override
  int get hashCode => Object.hash(
        id,
        disciplinaNome,
        turmaNome,
        dataAplicacao,
        Object.hashAll(questoes),
      );
}

/// Questão dentro de uma prova com ordem, peso personalizado e valor bruto.
class QuestaoProva {
  final int id;
  final int questaoId;
  final int ordem;
  final String? nivelPesoPersonalizado;
  final double valorBruto; // Valor bruto da questão (calculado no backend)
  final Questao questao;

  const QuestaoProva({
    required this.id,
    required this.questaoId,
    required this.ordem,
    this.nivelPesoPersonalizado,
    required this.valorBruto,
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

      if (!json.containsKey('valor_bruto') || json['valor_bruto'] == null) {
        throw Exception('Campo valor_bruto não encontrado ou é null');
      }

      return QuestaoProva(
        id: json['id'] as int,
        questaoId: json['questao_id'] as int,
        ordem: json['ordem_questao'] as int,
        nivelPesoPersonalizado: json['nivel_peso_personalizado'] as String?,
        valorBruto: (json['valor_bruto'] as num).toDouble(),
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
      'valor_bruto': valorBruto,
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

/// DTOs para cálculo de nota normalizada

/// Cálculo detalhado de uma questão na prova.
class QuestaoCalculo {
  final int questaoId;
  final String titulo;
  final String tipoQuestao;
  final String nivelPeso;
  final double valorBruto;

  const QuestaoCalculo({
    required this.questaoId,
    required this.titulo,
    required this.tipoQuestao,
    required this.nivelPeso,
    required this.valorBruto,
  });

  factory QuestaoCalculo.fromJson(Map<String, dynamic> json) {
    return QuestaoCalculo(
      questaoId: json['questao_id'] as int,
      titulo: json['titulo'] as String,
      tipoQuestao: json['tipo_questao'] as String,
      nivelPeso: json['nivel_peso'] as String,
      valorBruto: (json['valor_bruto'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questao_id': questaoId,
      'titulo': titulo,
      'tipo_questao': tipoQuestao,
      'nivel_peso': nivelPeso,
      'valor_bruto': valorBruto,
    };
  }
}

/// Cálculo completo de uma prova (total bruto e fator de normalização).
class ProvaCalculo {
  final int provaId;
  final List<QuestaoCalculo> questoes;
  final double totalBrutoPossivel;
  final double fatorNormalizacao; // 10 / totalBrutoPossivel

  const ProvaCalculo({
    required this.provaId,
    required this.questoes,
    required this.totalBrutoPossivel,
    required this.fatorNormalizacao,
  });

  factory ProvaCalculo.fromJson(Map<String, dynamic> json) {
    return ProvaCalculo(
      provaId: json['prova_id'] as int,
      questoes: (json['questoes'] as List)
          .map((q) => QuestaoCalculo.fromJson(q as Map<String, dynamic>))
          .toList(),
      totalBrutoPossivel: (json['total_bruto_possivel'] as num).toDouble(),
      fatorNormalizacao: (json['fator_normalizacao'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prova_id': provaId,
      'questoes': questoes.map((q) => q.toJson()).toList(),
      'total_bruto_possivel': totalBrutoPossivel,
      'fator_normalizacao': fatorNormalizacao,
    };
  }
}
