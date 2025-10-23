import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/models/user.dart';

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
  final String refreshToken;
  final String tokenType;
  final User user;

  LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obrigatórios
      if (!json.containsKey('access_token') || json['access_token'] == null) {
        throw Exception('Campo access_token não encontrado ou é null');
      }

      if (!json.containsKey('refresh_token') ||
          json['refresh_token'] == null) {
        throw Exception('Campo refresh_token não encontrado ou é null');
      }

      if (!json.containsKey('token_type') || json['token_type'] == null) {
        throw Exception('Campo token_type não encontrado ou é null');
      }

      if (!json.containsKey('user') || json['user'] == null) {
        throw Exception('Campo user não encontrado ou é null');
      }

      if (json['user'] is! Map<String, dynamic>) {
        throw Exception('Campo user não é um objeto válido');
      }

      return LoginResponse(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        tokenType: json['token_type'] as String,
        user: User.fromJson(json['user'] as Map<String, dynamic>),
      );
    } catch (e) {
      rethrow;
    }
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
        // Validar se response.data não é null
        if (response.data == null) {
          throw AuthException(
            'Resposta vazia do servidor',
            statusCode: response.statusCode,
          );
        }

        // Validar se response.data é um Map
        if (response.data is! Map<String, dynamic>) {
          throw AuthException(
            'Formato de resposta inválido do servidor',
            statusCode: response.statusCode,
          );
        }

        final data = response.data as Map<String, dynamic>;

        // Validar campos obrigatórios
        if (!data.containsKey('access_token') || data['access_token'] == null) {
          throw AuthException(
            'Token de acesso não encontrado na resposta',
            statusCode: response.statusCode,
          );
        }

        if (!data.containsKey('user') || data['user'] == null) {
          throw AuthException(
            'Dados do usuário não encontrados na resposta',
            statusCode: response.statusCode,
          );
        }

        // Validar se user é um Map
        if (data['user'] is! Map<String, dynamic>) {
          throw AuthException(
            'Formato de dados do usuário inválido',
            statusCode: response.statusCode,
          );
        }

        return LoginResponse.fromJson(data);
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
      // Se já é uma AuthException, re-lançar
      if (e is AuthException) {
        rethrow;
      }

      throw AuthException('Erro inesperado: $e');
    }
  }

  /// Renova o access token usando o refresh token
  Future<LoginResponse> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        '/api/refresh',
        data: {
          'refresh_token': refreshToken,
        },
      );

      if (response.statusCode == 200) {
        // Validar resposta
        if (response.data == null) {
          throw AuthException('Resposta vazia do servidor');
        }

        if (response.data is! Map<String, dynamic>) {
          throw AuthException('Formato de resposta inválido do servidor');
        }

        final data = response.data as Map<String, dynamic>;
        return LoginResponse.fromJson(data);
      } else {
        throw AuthException(
          'Erro ao renovar token. Código: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw AuthException(
          'Sessão expirada. Por favor, faça login novamente.',
          statusCode: 401,
        );
      } else {
        throw AuthException(
          e.response?.data['detail'] ?? 'Erro ao renovar token',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is AuthException) {
        rethrow;
      }
      throw AuthException('Erro inesperado ao renovar token: $e');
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
