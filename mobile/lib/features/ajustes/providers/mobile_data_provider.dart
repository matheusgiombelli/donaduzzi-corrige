import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donaduzzi_corrige/core/theme/theme_provider.dart';

/// Notifier para gerenciar a configuração de dados móveis
class MobileDataNotifier extends Notifier<bool> {
  static const _key = 'useMobileData';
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

  /// Retorna true se deve usar dados móveis
  bool get isEnabled => state;

  /// Alterna a configuração de dados móveis
  Future<void> toggle() async {
    state = !state;
    await _prefs.setBool(_key, state);
  }

  /// Define a configuração manualmente
  Future<void> setEnabled({required bool enabled}) async {
    state = enabled;
    await _prefs.setBool(_key, state);
  }
}

/// Provider principal para dados móveis
final mobileDataProvider = NotifierProvider<MobileDataNotifier, bool>(() {
  return MobileDataNotifier();
});
