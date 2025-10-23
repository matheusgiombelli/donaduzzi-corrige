import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_middleware.dart';

/// Provider para a base URL da API
final baseUrlProvider = Provider<String>((ref) {
  return dotenv.get('BASE_URL', fallback: 'http://localhost:8000');
});

/// Provider para o timeout de conexão
final connectionTimeoutProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 30);
});

/// Provider para o timeout de recebimento
final receiveTimeoutProvider = Provider<Duration>((ref) {
  return const Duration(seconds: 30);
});

/// Provider principal do Dio client
final dioClientProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(baseUrlProvider);
  final connectionTimeout = ref.watch(connectionTimeoutProvider);
  final receiveTimeout = ref.watch(receiveTimeoutProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectionTimeout,
      receiveTimeout: receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status >= 200 && status < 300;
      },
    ),
  );

  // IMPORTANTE: AuthInterceptor deve ser adicionado ANTES do ErrorInterceptor
  // para que o token seja adicionado antes de qualquer tratamento de erro
  dio.interceptors.add(ref.read(authInterceptorProvider));
  dio.interceptors.add(_ErrorInterceptor());

  return dio;
});

/// Interceptor para tratamento de erros
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String errorMessage;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Tempo de conexão excedido';
        break;
      case DioExceptionType.badResponse:
        errorMessage = _handleBadResponse(err.response?.statusCode);
        break;
      case DioExceptionType.cancel:
        errorMessage = 'Requisição cancelada';
        break;
      case DioExceptionType.connectionError:
        errorMessage = 'Erro de conexão';
        break;
      case DioExceptionType.badCertificate:
        errorMessage = 'Certificado inválido';
        break;
      case DioExceptionType.unknown:
        errorMessage = 'Erro desconhecido';
        break;
    }

    final customError = DioException(
      requestOptions: err.requestOptions,
      response: err.response,
      type: err.type,
      error: errorMessage,
    );

    handler.next(customError);
  }

  String _handleBadResponse(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Requisição inválida';
      case 401:
        return 'Não autorizado';
      case 403:
        return 'Acesso negado';
      case 404:
        return 'Recurso não encontrado';
      case 500:
        return 'Erro no servidor';
      case 502:
        return 'Servidor indisponível';
      case 503:
        return 'Serviço indisponível';
      default:
        return 'Erro ao processar requisição';
    }
  }
}
