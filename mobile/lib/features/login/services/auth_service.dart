import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

/// Exceção de autenticação
class AuthException implements Exception {
  final String message;
  final int? statusCode;

  AuthException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Resposta do login
class LoginResponse {
  final String accessToken;
  final String tokenType;

  LoginResponse({
    required this.accessToken,
    required this.tokenType,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }
}

/// Serviço de autenticação
class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  /// Realiza o login e retorna o token JWT
  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      } else {
        throw AuthException(
          'Erro ao fazer login. Código: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw AuthException(
          'Email ou senha incorretos',
          statusCode: 401,
        );
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw AuthException(
          'Tempo de conexão esgotado. Verifique sua internet.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw AuthException(
          'Erro de conexão. Verifique se o servidor está rodando.',
        );
      } else {
        throw AuthException(
          e.response?.data['detail'] ?? 'Erro ao fazer login',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      throw AuthException('Erro inesperado: $e');
    }
  }

  /// Logout (limpa token localmente, não há endpoint de logout no backend)
  Future<void> logout() async {
    // Logout é feito apenas localmente limpando o token
    // O AuthTokenNotifier vai cuidar disso
    return;
  }
}

/// Provider do AuthService
final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return AuthService(dio);
});
