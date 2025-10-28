/// Exception personalizada para erros relacionados a disciplinas.
class DisciplinaException implements Exception {
  final String message;
  final int? statusCode;

  DisciplinaException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
