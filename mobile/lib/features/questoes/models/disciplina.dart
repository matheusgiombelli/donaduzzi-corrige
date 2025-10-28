/// Model para Disciplina.
///
/// Representa uma disciplina do banco de dados com validação robusta no fromJson.
class Disciplina {
  final int id;
  final String nome;
  final int usuarioId;
  final bool ativo;

  const Disciplina({
    required this.id,
    required this.nome,
    required this.usuarioId,
    required this.ativo,
  });

  /// Converte JSON do backend para objeto Disciplina.
  ///
  /// Implementa validação multi-layer seguindo o padrão do projeto.
  factory Disciplina.fromJson(Map<String, dynamic> json) {
    try {
      // Layer 1: Validate required fields exist and are not null
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('nome') || json['nome'] == null) {
        throw Exception('Campo nome não encontrado ou é null');
      }

      if (!json.containsKey('usuario_id') || json['usuario_id'] == null) {
        throw Exception('Campo usuario_id não encontrado ou é null');
      }

      if (!json.containsKey('ativo') || json['ativo'] == null) {
        throw Exception('Campo ativo não encontrado ou é null');
      }

      // Layer 2: Validate types
      if (json['nome'] is! String) {
        throw Exception('Campo nome não é uma string');
      }

      if (json['ativo'] is! bool) {
        throw Exception('Campo ativo não é um boolean');
      }

      // Layer 3: Parse with validated data
      return Disciplina(
        id: json['id'] as int,
        nome: json['nome'] as String,
        usuarioId: json['usuario_id'] as int,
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
      'usuario_id': usuarioId,
      'ativo': ativo,
    };
  }

  /// Cria uma cópia do objeto com campos opcionalmente substituídos.
  Disciplina copyWith({
    int? id,
    String? nome,
    int? usuarioId,
    bool? ativo,
  }) {
    return Disciplina(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      usuarioId: usuarioId ?? this.usuarioId,
      ativo: ativo ?? this.ativo,
    );
  }

  @override
  String toString() =>
      'Disciplina(id: $id, nome: $nome, usuarioId: $usuarioId, ativo: $ativo)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Disciplina &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nome == other.nome &&
          usuarioId == other.usuarioId &&
          ativo == other.ativo;

  @override
  int get hashCode => Object.hash(id, nome, usuarioId, ativo);
}
