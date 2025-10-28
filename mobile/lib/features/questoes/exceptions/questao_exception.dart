/// Exception personalizada para erros relacionados a questões.
class QuestaoException implements Exception {
  final String message;
  final int? statusCode;

  QuestaoException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
