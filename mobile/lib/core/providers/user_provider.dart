import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donaduzzi_corrige/core/models/user.dart';
import 'package:donaduzzi_corrige/core/network/auth_middleware.dart';

const String _userKey = 'current_user';

/// Provider que indica se a inicialização da autenticação foi completada
/// Usado pelos route guards para saber se os dados já foram carregados
final authInitializedProvider = NotifierProvider<AuthInitializedNotifier, bool>(
  AuthInitializedNotifier.new,
);

/// Notifier para gerenciar o estado de inicialização
class AuthInitializedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setInitialized(bool value) {
    state = value;
  }
}

/// Provider para inicialização assíncrona da autenticação
/// Este provider aguarda o carregamento TANTO do token QUANTO dos dados do usuário
final authInitializationProvider = FutureProvider<void>((ref) async {
  // IMPORTANTE: Aguarda carregamento de AMBOS em paralelo
  await Future.wait([
    ref.read(authTokenProvider.notifier).loadToken(),
    ref.read(userProvider.notifier).loadUser(),
  ]);

  // Marca como inicializado após carregar
  ref.read(authInitializedProvider.notifier).setInitialized(true);
});

/// Provider para o usuário autenticado
final userProvider = NotifierProvider<UserNotifier, User?>(
  UserNotifier.new,
);

/// Notifier para gerenciar o estado do usuário autenticado
class UserNotifier extends Notifier<User?> {
  @override
  User? build() {
    // Retorna null inicialmente
    // O carregamento será feito explicitamente via loadUser()
    return null;
  }

  /// Carrega o usuário do armazenamento local
  /// Este método é público para ser chamado pelo authInitializationProvider
  Future<void> loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        state = User.fromJson(userMap);
      }
    } catch (_) {
      // Se houver erro ao carregar, mantém null
      state = null;
    }
  }

  /// Salva o usuário no armazenamento local e atualiza o estado
  Future<void> setUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_userKey, userJson);
      state = user;
    } catch (_) {
      // Se houver erro ao salvar, não atualiza o estado
    }
  }

  /// Remove o usuário do armazenamento local e limpa o estado
  Future<void> clearUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
      state = null;
    } catch (_) {
      // Se houver erro ao remover, limpa o estado mesmo assim
      state = null;
    }
  }

  /// Verifica se há um usuário autenticado
  bool get isAuthenticated => state != null;
}
