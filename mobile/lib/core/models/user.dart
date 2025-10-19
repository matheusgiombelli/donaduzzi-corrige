enum TipoUsuario {
  professor,
  coordenador;

  /// Converte string para enum
  static TipoUsuario fromString(String value) {
    return TipoUsuario.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TipoUsuario.professor,
    );
  }

  String toJson() => name;
}

class User {
  final int id;
  final String nome;
  final String email;
  final TipoUsuario tipoUsuario;

  const User({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipoUsuario,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('id') || json['id'] == null) {
        throw Exception('Campo id não encontrado ou é null');
      }

      if (!json.containsKey('nome') || json['nome'] == null) {
        throw Exception('Campo nome não encontrado ou é null');
      }

      if (!json.containsKey('email') || json['email'] == null) {
        throw Exception('Campo email não encontrado ou é null');
      }

      if (!json.containsKey('tipo_usuario') || json['tipo_usuario'] == null) {
        throw Exception('Campo tipo_usuario não encontrado ou é null');
      }

      return User(
        id: json['id'] as int,
        nome: json['nome'] as String,
        email: json['email'] as String,
        tipoUsuario: TipoUsuario.fromString(json['tipo_usuario'] as String),
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'tipo_usuario': tipoUsuario.toJson(),
    };
  }

  /// Cria uma cópia do User com campos opcionalmente modificados
  User copyWith({
    int? id,
    String? nome,
    String? email,
    TipoUsuario? tipoUsuario,
  }) {
    return User(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      tipoUsuario: tipoUsuario ?? this.tipoUsuario,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nome == other.nome &&
          email == other.email &&
          tipoUsuario == other.tipoUsuario;

  @override
  int get hashCode =>
      id.hashCode ^ nome.hashCode ^ email.hashCode ^ tipoUsuario.hashCode;

  @override
  String toString() {
    return 'User(id: $id, nome: $nome, email: $email, tipoUsuario: $tipoUsuario)';
  }
}
