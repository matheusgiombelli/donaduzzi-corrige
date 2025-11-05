/// Exception específica para erros relacionados a Turmas.
///
/// Encapsula erros HTTP e de validação do service de turmas.
class TurmaException implements Exception {
  final String message;
  final int? statusCode;

  TurmaException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
