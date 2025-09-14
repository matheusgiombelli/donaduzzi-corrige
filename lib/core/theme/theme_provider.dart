import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_colors.dart';

/// Provider para SharedPreferences
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

/// Notifier para gerenciar o tema
class ThemeNotifier extends Notifier<bool> {
  static const _key = 'isDarkMode';
  late SharedPreferences _prefs;

  @override
  bool build() {
    // Obtém SharedPreferences do provider
    final prefsAsync = ref.watch(sharedPreferencesProvider);

    return prefsAsync.when(
      data: (prefs) {
        _prefs = prefs;
        return prefs.getBool(_key) ?? false;
      },
      loading: () => false,
      error: (_, __) => false,
    );
  }

  /// Retorna true se o tema escuro está ativo
  bool get isDark => state;

  /// Retorna o Brightness atual
  Brightness get brightness => state ? Brightness.dark : Brightness.light;

  /// Retorna a paleta de cores atual (tipada corretamente)
  AppColorsBase get colors => state ? AppColors.dark : AppColors.light;

  /// Alterna entre tema claro e escuro
  Future<void> toggleTheme() async {
    state = !state;
    await _prefs.setBool(_key, state);
  }

  /// Define o tema manualmente
  Future<void> setTheme({required bool isDark}) async {
    state = isDark;
    await _prefs.setBool(_key, state);
  }
}

/// Provider principal do tema
final themeProvider = NotifierProvider<ThemeNotifier, bool>(() {
  return ThemeNotifier();
});

/// Provider conveniente para acessar as cores tipado
final colorsProvider = Provider<AppColorsBase>((ref) {
  final isDark = ref.watch(themeProvider);
  return isDark ? AppColors.dark : AppColors.light;
});

/// Provider conveniente para o Brightness
final brightnessProvider = Provider<Brightness>((ref) {
  final isDark = ref.watch(themeProvider);
  return isDark ? Brightness.dark : Brightness.light;
});