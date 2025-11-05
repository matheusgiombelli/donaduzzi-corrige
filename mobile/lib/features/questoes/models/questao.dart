/// Model para Alternativa de uma questão.
class Alternativa {
  final int id;
  final int questaoId;
  final String texto;
  final bool correta;
  final int ordem;

  const Alternativa({
    required this.id,
    required this.questaoId,
    required this.texto,
    required this.correta,
    required this.ordem,
  });

  /// Converte JSON do backend para objeto Alternativa.
  factory Alternativa.fromJson(Map<String, dynamic> json) {
    try {
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }
      if (!json.containsKey('questao_id') || json['questao_id'] == null) {
        throw Exception('Campo questao_id não encontrado ou é null');
      }
      if (!json.containsKey('texto') || json['texto'] == null) {
        throw Exception('Campo texto não encontrado ou é null');
      }
      if (!json.containsKey('correta')) {
        throw Exception('Campo correta não encontrado');
      }
      if (!json.containsKey('ordem') || json['ordem'] == null) {
        throw Exception('Campo ordem não encontrado ou é null');
      }

      return Alternativa(
        id: json['id'] as int,
        questaoId: json['questao_id'] as int,
        texto: json['texto'] as String,
        correta: json['correta'] as bool,
        ordem: json['ordem'] as int,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Converte objeto para JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questao_id': questaoId,
      'texto': texto,
      'correta': correta,
      'ordem': ordem,
    };
  }

  @override
  String toString() => 'Alternativa(id: $id, ordem: $ordem, correta: $correta)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Alternativa &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          questaoId == other.questaoId &&
          texto == other.texto &&
          correta == other.correta &&
          ordem == other.ordem;

  @override
  int get hashCode => Object.hash(id, questaoId, texto, correta, ordem);
}

/// Model para Questão.
///
/// Representa uma questão do banco de dados com validação robusta no fromJson.
class Questao {
  final int id;
  final String titulo;
  final String enunciado;
  final String? imagemUrl;
  final TipoQuestao tipoQuestao;
  final NivelPeso nivelPeso;
  final int disciplinaId;
  final int? numeroLinhas;
  final List<Alternativa> alternativas;

  const Questao({
    required this.id,
    required this.titulo,
    required this.enunciado,
    this.imagemUrl,
    required this.tipoQuestao,
    required this.nivelPeso,
    required this.disciplinaId,
    this.numeroLinhas,
    this.alternativas = const [],
  });

  /// Converte JSON do backend para objeto Questao.
  ///
  /// Implementa validação multi-layer seguindo o padrão do projeto.
  factory Questao.fromJson(Map<String, dynamic> json) {
    try {
      // Layer 1: Validate required fields exist and are not null
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('titulo') || json['titulo'] == null) {
        throw Exception('Campo titulo não encontrado ou é null');
      }

      if (!json.containsKey('enunciado') || json['enunciado'] == null) {
        throw Exception('Campo enunciado não encontrado ou é null');
      }

      if (!json.containsKey('tipo_questao') || json['tipo_questao'] == null) {
        throw Exception('Campo tipo_questao não encontrado ou é null');
      }

      if (!json.containsKey('nivel_peso') || json['nivel_peso'] == null) {
        throw Exception('Campo nivel_peso não encontrado ou é null');
      }

      if (!json.containsKey('disciplina_id') ||
          json['disciplina_id'] == null) {
        throw Exception('Campo disciplina_id não encontrado ou é null');
      }

      // Layer 2: Validate types
      if (json['tipo_questao'] is! String) {
        throw Exception('Campo tipo_questao não é uma string');
      }

      if (json['nivel_peso'] is! String) {
        throw Exception('Campo nivel_peso não é uma string');
      }

      // Layer 3: Parse alternativas if present
      List<Alternativa> alternativas = [];
      if (json.containsKey('alternativas') && json['alternativas'] != null) {
        if (json['alternativas'] is List) {
          alternativas = (json['alternativas'] as List)
              .map((altJson) => Alternativa.fromJson(altJson as Map<String, dynamic>))
              .toList();
        }
      }

      // Layer 4: Parse with validated data
      return Questao(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        enunciado: json['enunciado'] as String,
        imagemUrl: json['imagem_url'] as String?,
        tipoQuestao: TipoQuestao.fromString(json['tipo_questao'] as String),
        nivelPeso: NivelPeso.fromString(json['nivel_peso'] as String),
        disciplinaId: json['disciplina_id'] as int,
        numeroLinhas: json['numero_linhas'] as int?,
        alternativas: alternativas,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Converte objeto para JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'enunciado': enunciado,
      'imagem_url': imagemUrl,
      'tipo_questao': tipoQuestao.value,
      'nivel_peso': nivelPeso.value,
      'disciplina_id': disciplinaId,
      'numero_linhas': numeroLinhas,
      'alternativas': alternativas.map((alt) => alt.toJson()).toList(),
    };
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Questao copyWith({
    int? id,
    String? titulo,
    String? enunciado,
    String? imagemUrl,
    TipoQuestao? tipoQuestao,
    NivelPeso? nivelPeso,
    int? disciplinaId,
    int? numeroLinhas,
    List<Alternativa>? alternativas,
  }) {
    return Questao(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      enunciado: enunciado ?? this.enunciado,
      imagemUrl: imagemUrl ?? this.imagemUrl,
      tipoQuestao: tipoQuestao ?? this.tipoQuestao,
      nivelPeso: nivelPeso ?? this.nivelPeso,
      disciplinaId: disciplinaId ?? this.disciplinaId,
      numeroLinhas: numeroLinhas ?? this.numeroLinhas,
      alternativas: alternativas ?? this.alternativas,
    );
  }

  /// Label do tipo para exibição (pt-BR).
  String get tipoLabel {
    switch (tipoQuestao) {
      case TipoQuestao.multiplaEscolha:
        return 'Múltipla Escolha';
      case TipoQuestao.dissertativa:
        return 'Dissertativa';
    }
  }

  /// Label do peso para exibição (pt-BR).
  String get pesoLabel {
    switch (nivelPeso) {
      case NivelPeso.baixo:
        return 'Baixo';
      case NivelPeso.medio:
        return 'Médio';
      case NivelPeso.alto:
        return 'Alto';
    }
  }

  @override
  String toString() =>
      'Questao(id: $id, titulo: $titulo, tipo: $tipoQuestao, peso: $nivelPeso)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Questao) return false;
    if (runtimeType != other.runtimeType) return false;

    // Compare all fields including alternativas
    bool alternativasEqual = alternativas.length == other.alternativas.length;
    if (alternativasEqual) {
      for (int i = 0; i < alternativas.length; i++) {
        if (alternativas[i] != other.alternativas[i]) {
          alternativasEqual = false;
          break;
        }
      }
    }

    return id == other.id &&
        titulo == other.titulo &&
        enunciado == other.enunciado &&
        imagemUrl == other.imagemUrl &&
        tipoQuestao == other.tipoQuestao &&
        nivelPeso == other.nivelPeso &&
        disciplinaId == other.disciplinaId &&
        alternativasEqual;
  }

  @override
  int get hashCode => Object.hash(
        id,
        titulo,
        enunciado,
        imagemUrl,
        tipoQuestao,
        nivelPeso,
        disciplinaId,
        Object.hashAll(alternativas),
      );
}

/// Enum para tipo de questão.
enum TipoQuestao {
  multiplaEscolha('multipla_escolha'),
  dissertativa('dissertativa');

  final String value;
  const TipoQuestao(this.value);

  static TipoQuestao fromString(String value) {
    return TipoQuestao.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TipoQuestao.multiplaEscolha,
    );
  }

  String toJson() => value;
}

/// Enum para nível de peso da questão.
enum NivelPeso {
  baixo('baixo'),
  medio('medio'),
  alto('alto');

  final String value;
  const NivelPeso(this.value);

  static NivelPeso fromString(String value) {
    return NivelPeso.values.firstWhere(
      (e) => e.value == value,
      orElse: () => NivelPeso.baixo,
    );
  }

  String toJson() => value;
}
