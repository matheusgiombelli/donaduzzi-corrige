import 'package:donaduzzi_corrige/features/questoes/models/questao.dart';

/// Model para Prova.
///
/// Representa uma prova do sistema com suas questões associadas.
class Prova {
  final int id;
  final String disciplinaNome;
  final String turmaNome;
  final DateTime data;
  final List<Questao> questoes;

  const Prova({
    required this.id,
    required this.disciplinaNome,
    required this.turmaNome,
    required this.data,
    this.questoes = const [],
  });

  /// Converte JSON do backend para objeto Prova.
  factory Prova.fromJson(Map<String, dynamic> json) {
    try {
      // Layer 1: Validate required fields exist and are not null
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('disciplina_nome') || json['disciplina_nome'] == null) {
        throw Exception('Campo disciplina_nome não encontrado ou é null');
      }

      if (!json.containsKey('turma_nome') || json['turma_nome'] == null) {
        throw Exception('Campo turma_nome não encontrado ou é null');
      }

      if (!json.containsKey('data') || json['data'] == null) {
        throw Exception('Campo data não encontrado ou é null');
      }

      // Layer 2: Parse questoes if present
      List<Questao> questoes = [];
      if (json.containsKey('questoes') && json['questoes'] != null) {
        if (json['questoes'] is List) {
          questoes = (json['questoes'] as List)
              .map((questaoJson) => Questao.fromJson(questaoJson as Map<String, dynamic>))
              .toList();
        }
      }

      // Layer 3: Parse with validated data
      return Prova(
        id: json['id'] as int,
        disciplinaNome: json['disciplina_nome'] as String,
        turmaNome: json['turma_nome'] as String,
        data: DateTime.parse(json['data'] as String),
        questoes: questoes,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Converte objeto para JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'disciplina_nome': disciplinaNome,
      'turma_nome': turmaNome,
      'data': data.toIso8601String(),
      'questoes': questoes.map((q) => q.toJson()).toList(),
    };
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Prova copyWith({
    int? id,
    String? disciplinaNome,
    String? turmaNome,
    DateTime? data,
    List<Questao>? questoes,
  }) {
    return Prova(
      id: id ?? this.id,
      disciplinaNome: disciplinaNome ?? this.disciplinaNome,
      turmaNome: turmaNome ?? this.turmaNome,
      data: data ?? this.data,
      questoes: questoes ?? this.questoes,
    );
  }

  /// Exporta a prova como texto formatado.
  String exportarComoTexto() {
    final buffer = StringBuffer();
    buffer.writeln('Prova: $disciplinaNome - $turmaNome - ${_formatarData(data)}');
    buffer.writeln('-------------------------------');

    for (var i = 0; i < questoes.length; i++) {
      final questao = questoes[i];
      buffer.writeln(
        '${i + 1}. ${questao.titulo} (${questao.tipoLabel}, peso: ${questao.pesoLabel})',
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
      'Prova(id: $id, disciplina: $disciplinaNome, turma: $turmaNome, questoes: ${questoes.length})';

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
        data == other.data &&
        questoesEqual;
  }

  @override
  int get hashCode => Object.hash(
        id,
        disciplinaNome,
        turmaNome,
        data,
        Object.hashAll(questoes),
      );
}
