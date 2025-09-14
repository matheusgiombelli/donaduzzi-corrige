import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/cupertino.dart';

import 'app_colors.dart';
import 'theme_provider.dart';

/// Extensão para facilitar o acesso ao tema via WidgetRef
extension ThemeExtension on WidgetRef {
  /// Acesso rápido às cores tipadas
  AppColorsBase get colors => watch(colorsProvider);

  /// Verifica se está no modo escuro
  bool get isDark => watch(themeProvider);

  /// Acesso ao brightness
  Brightness get brightness => watch(brightnessProvider);

  /// Alterna o tema
  void toggleTheme() => read(themeProvider.notifier).toggleTheme();

  /// Define o tema manualmente
  Future<void> setTheme({required bool isDark}) => 
    read(themeProvider.notifier).setTheme(isDark: isDark);
}

/// Extensão para acesso direto às cores via BuildContext
extension ThemeContextExtension on BuildContext {
  /// Acesso às cores do tema atual via ProviderContainer
  AppColorsBase get colors {
    final container = ProviderScope.containerOf(this, listen: true);
    return container.read(colorsProvider);
  }

  /// Verifica se está no modo escuro
  bool get isDark {
    final container = ProviderScope.containerOf(this, listen: true);
    return container.read(themeProvider);
  }

  /// Acesso ao brightness
  Brightness get brightness {
    final container = ProviderScope.containerOf(this, listen: true);
    return container.read(brightnessProvider);
  }
}