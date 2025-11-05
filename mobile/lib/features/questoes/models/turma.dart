/// Model para Turma.
/// Representa uma turma do banco de dados com validação robusta no fromJson.
class Turma {
  final int id;
  final String nome;
  final int ano;
  final int semestre;
  final int disciplinaId;
  final bool ativo;

  const Turma({
    required this.id,
    required this.nome,
    required this.ano,
    required this.semestre,
    required this.disciplinaId,
    required this.ativo,
  });

  /// Converte JSON do backend para objeto Turma.
  ///
  /// Implementa validação multi-layer seguindo o padrão do projeto.
  factory Turma.fromJson(Map<String, dynamic> json) {
    try {
      // Layer 1: Validate required fields exist and are not null
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('nome') || json['nome'] == null) {
        throw Exception('Campo nome não encontrado ou é null');
      }

      if (!json.containsKey('ano') || json['ano'] == null) {
        throw Exception('Campo ano não encontrado ou é null');
      }

      if (!json.containsKey('semestre') || json['semestre'] == null) {
        throw Exception('Campo semestre não encontrado ou é null');
      }

      if (!json.containsKey('disciplina_id') || json['disciplina_id'] == null) {
        throw Exception('Campo disciplina_id não encontrado ou é null');
      }

      if (!json.containsKey('ativo') || json['ativo'] == null) {
        throw Exception('Campo ativo não encontrado ou é null');
      }

      // Layer 2: Validate types
      if (json['nome'] is! String) {
        throw Exception('Campo nome não é uma string');
      }

      if (json['ano'] is! int) {
        throw Exception('Campo ano não é um inteiro');
      }

      if (json['semestre'] is! int) {
        throw Exception('Campo semestre não é um inteiro');
      }

      if (json['disciplina_id'] is! int) {
        throw Exception('Campo disciplina_id não é um inteiro');
      }

      if (json['ativo'] is! bool) {
        throw Exception('Campo ativo não é um boolean');
      }

      // Layer 3: Parse with validated data
      return Turma(
        id: json['id'] as int,
        nome: json['nome'] as String,
        ano: json['ano'] as int,
        semestre: json['semestre'] as int,
        disciplinaId: json['disciplina_id'] as int,
        ativo: json['ativo'] as bool,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Converte objeto para JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'ano': ano,
      'semestre': semestre,
      'disciplina_id': disciplinaId,
      'ativo': ativo,
    };
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Turma copyWith({
    int? id,
    String? nome,
    int? ano,
    int? semestre,
    int? disciplinaId,
    bool? ativo,
  }) {
    return Turma(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      ano: ano ?? this.ano,
      semestre: semestre ?? this.semestre,
      disciplinaId: disciplinaId ?? this.disciplinaId,
      ativo: ativo ?? this.ativo,
    );
  }

  /// Retorna uma string descritiva da turma (ex: "Turma A - 2024/1").
  String get descricao => '$nome - $ano/$semestre';

  @override
  String toString() =>
      'Turma(id: $id, nome: $nome, ano: $ano, semestre: $semestre, disciplinaId: $disciplinaId, ativo: $ativo)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Turma &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nome == other.nome &&
          ano == other.ano &&
          semestre == other.semestre &&
          disciplinaId == other.disciplinaId &&
          ativo == other.ativo;

  @override
  int get hashCode => Object.hash(id, nome, ano, semestre, disciplinaId, ativo);
}
