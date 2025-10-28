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

  const Questao({
    required this.id,
    required this.titulo,
    required this.enunciado,
    this.imagemUrl,
    required this.tipoQuestao,
    required this.nivelPeso,
    required this.disciplinaId,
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

      // Layer 3: Parse with validated data
      return Questao(
        id: json['id'] as int,
        titulo: json['titulo'] as String,
        enunciado: json['enunciado'] as String,
        imagemUrl: json['imagem_url'] as String?,
        tipoQuestao: TipoQuestao.fromString(json['tipo_questao'] as String),
        nivelPeso: NivelPeso.fromString(json['nivel_peso'] as String),
        disciplinaId: json['disciplina_id'] as int,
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
  }) {
    return Questao(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      enunciado: enunciado ?? this.enunciado,
      imagemUrl: imagemUrl ?? this.imagemUrl,
      tipoQuestao: tipoQuestao ?? this.tipoQuestao,
      nivelPeso: nivelPeso ?? this.nivelPeso,
      disciplinaId: disciplinaId ?? this.disciplinaId,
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
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Questao &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          titulo == other.titulo &&
          enunciado == other.enunciado &&
          imagemUrl == other.imagemUrl &&
          tipoQuestao == other.tipoQuestao &&
          nivelPeso == other.nivelPeso &&
          disciplinaId == other.disciplinaId;

  @override
  int get hashCode => Object.hash(
        id,
        titulo,
        enunciado,
        imagemUrl,
        tipoQuestao,
        nivelPeso,
        disciplinaId,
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
