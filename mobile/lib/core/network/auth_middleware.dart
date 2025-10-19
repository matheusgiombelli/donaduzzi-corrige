import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donaduzzi_corrige/core/models/user.dart';
import 'package:donaduzzi_corrige/core/providers/user_provider.dart';
import 'package:donaduzzi_corrige/core/utils/jwt_utils.dart';
import 'dio_client.dart';

const String _tokenKey = 'auth_token';
const String _refreshTokenKey = 'refresh_token';

/// Provider para o token de autenticação
final authTokenProvider = NotifierProvider<AuthTokenNotifier, String?>(
  AuthTokenNotifier.new,
);

/// Notifier para gerenciar o token de autenticação
class AuthTokenNotifier extends Notifier<String?> {
  @override
  String? build() {
    // Retorna null inicialmente
    // O carregamento será feito explicitamente via loadToken()
    return null;
  }

  /// Carrega o token do armazenamento local
  /// Este método é público para ser chamado pelo authInitializationProvider
  Future<void> loadToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null) {
        // Verifica se o token está expirado antes de restaurá-lo
        if (!JwtUtils.isTokenExpired(token)) {
          state = token;
        } else {
          // Token expirado, remove do armazenamento
          await prefs.remove(_tokenKey);
          await prefs.remove(_refreshTokenKey);
          state = null;
        }
      }
    } catch (_) {
      state = null;
    }
  }

  Future<void> setToken(String token, {String? refreshToken}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      if (refreshToken != null) {
        await prefs.setString(_refreshTokenKey, refreshToken);
      }
      state = token;
    } catch (_) {}
  }

  Future<void> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_refreshTokenKey);
      state = null;
    } catch (_) {
      // Se houver erro ao remover, limpa o estado mesmo assim
      state = null;
    }
  }

  /// Obtém o refresh token armazenado
  Future<String?> getRefreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_refreshTokenKey);
    } catch (_) {
      return null;
    }
  }

  /// Verifica se o token atual está válido (não expirado)
  bool get isTokenValid {
    final token = state;
    if (token == null) return false;
    return !JwtUtils.isTokenExpired(token);
  }

  /// Verifica se o token está próximo de expirar (menos de 5 minutos)
  bool get isTokenExpiringSoon {
    final token = state;
    if (token == null) return true;
    return JwtUtils.isTokenExpiringSoon(token);
  }

  /// Obtém informações de tempo do token
  TokenTimeInfo? get tokenTimeInfo {
    final token = state;
    return JwtUtils.getTokenTimeInfo(token);
  }
}

/// Interceptor de autenticação com auto-refresh inteligente
class AuthInterceptor extends Interceptor {
  final Ref ref;

  AuthInterceptor(this.ref);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = ref.read(authTokenProvider);
    final tokenNotifier = ref.read(authTokenProvider.notifier);

    // Se não tem token, continua sem autorização
    if (token == null || token.isEmpty) {
      return handler.next(options);
    }

    // Verifica se o token está expirado ou expirando em breve
    if (tokenNotifier.isTokenExpiringSoon) {
      // Tenta renovar o token automaticamente
      final refreshSuccess = await _tryRefreshToken();

      if (refreshSuccess) {
        // Token renovado com sucesso, pega o novo
        final newToken = ref.read(authTokenProvider);
        if (newToken != null) {
          options.headers['Authorization'] = 'Bearer $newToken';
        }
      } else {
        // Falha ao renovar, limpa tudo e retorna erro
        await _clearAuthData();
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: 'Sessão expirada. Por favor, faça login novamente.',
          ),
        );
      }
    } else {
      // Token ainda válido, usa normalmente
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Se receber 401, tenta refresh uma vez antes de deslogar
    if (err.response?.statusCode == 401) {
      // Tenta renovar o token
      final refreshSuccess = await _tryRefreshToken();

      if (refreshSuccess) {
        // Token renovado, tenta repetir a requisição original
        final newToken = ref.read(authTokenProvider);
        if (newToken != null) {
          // Atualiza o header com o novo token
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';

          // Cria um novo Dio para repetir a requisição
          final dio = Dio(
            BaseOptions(
              baseUrl: err.requestOptions.baseUrl,
              headers: err.requestOptions.headers,
            ),
          );

          try {
            // Repete a requisição original
            final response = await dio.request(
              err.requestOptions.path,
              options: Options(
                method: err.requestOptions.method,
                headers: err.requestOptions.headers,
              ),
              data: err.requestOptions.data,
              queryParameters: err.requestOptions.queryParameters,
            );

            // Retorna a resposta bem-sucedida
            return handler.resolve(response);
          } catch (e) {
            // Se falhar novamente, limpa tudo
            await _clearAuthData();
          }
        }
      } else {
        // Falha ao renovar, limpa tudo
        await _clearAuthData();
      }
    }

    handler.next(err);
  }

  /// Tenta renovar o token usando o refresh token
  /// Retorna true se conseguiu renovar, false caso contrário
  Future<bool> _tryRefreshToken() async {
    try {
      final tokenNotifier = ref.read(authTokenProvider.notifier);
      final refreshToken = await tokenNotifier.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      // Verifica se o refresh token também está expirado
      if (JwtUtils.isTokenExpired(refreshToken)) {
        return false;
      }

      // Cria uma instância do AuthService SEM o AuthInterceptor
      // para evitar loop infinito
      final dio = Dio(
        BaseOptions(
          baseUrl: ref.read(baseUrlProvider),
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Chama o endpoint de refresh
      final response = await dio.post(
        '/api/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;

        final newAccessToken = data['access_token'] as String?;
        final newRefreshToken = data['refresh_token'] as String?;

        if (newAccessToken != null) {
          // Salva os novos tokens
          await tokenNotifier.setToken(
            newAccessToken,
            refreshToken: newRefreshToken,
          );

          // Atualiza dados do usuário se vier na resposta
          if (data.containsKey('user') && data['user'] != null) {
            final userMap = data['user'] as Map<String, dynamic>;
            final user = User.fromJson(userMap);
            await ref.read(userProvider.notifier).setUser(user);
          }

          return true;
        }
      }

      return false;
    } catch (e) {
      // Qualquer erro ao renovar, retorna false
      return false;
    }
  }

  /// Limpa todos os dados de autenticação
  Future<void> _clearAuthData() async {
    await ref.read(authTokenProvider.notifier).clearToken();
    await ref.read(userProvider.notifier).clearUser();
    // Reseta o flag de inicialização
    ref.read(authInitializedProvider.notifier).setInitialized(false);
  }
}

/// Provider do interceptor de autenticação
final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  return AuthInterceptor(ref);
});