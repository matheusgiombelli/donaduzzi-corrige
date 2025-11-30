/// Exception customizada para erros relacionados à feature Home.
///
/// Usada para encapsular erros de rede, validação ou lógica de negócio
/// específicos da feature Home.
class HomeException implements Exception {
  /// Mensagem de erro descritiva.
  final String message;

  /// Código de status HTTP opcional (se aplicável).
  final int? statusCode;

  /// Cria uma nova instância de [HomeException].
  ///
  /// [message] é a mensagem de erro descritiva.
  /// [statusCode] é o código de status HTTP opcional.
  HomeException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
