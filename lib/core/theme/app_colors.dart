import 'package:flutter/material.dart';

class AppColors {
  /// Paleta do tema Claro
  static const light = _LightColors();

  /// Paleta do tema Escuro
  static const dark = _DarkColors();
}

/// Tema Claro
class _LightColors {
  const _LightColors();

  // Principais
  final Color primary = const Color(0xFFA90F2E);
  final Color primaryVariant = const Color(0xFF7C0B22);
  final Color secondary = const Color(0xFFF6CDD4);
  final Color callToAction = const Color(0xFFC62828); // Um vermelho vibrante para botões de ação

  // Fundo e superfícies
  final Color background = const Color(0xFFF7F7F9);
  final Color surface = const Color(0xFFFFFFFF);

  // Texto
  final Color text = const Color(0xFF2B2B2B);
  final Color muted = const Color(0xFF8C8C8C);

  // Extras
  final Color border = const Color(0xFFE0E0E0);
  final Color error = const Color(0xFFB00020);
}

/// Tema Escuro
class _DarkColors {
  const _DarkColors();

  // Principais
  final Color primary = const Color(0xFFB73748);
  final Color primaryVariant = const Color(0xFF7C0B22);
  final Color secondary = const Color(0xFFDAA8B2);
  final Color callToAction = const Color(0xFFE57373); // Um vermelho mais claro para botões de ação no tema escuro

  // Fundo e superfícies
  final Color background = const Color(0xFF121212);
  final Color surface = const Color(0xFF1E1E1E);

  // Texto
  final Color text = const Color(0xFFE0E0E0);
  final Color muted = const Color(0xFFB0B0B0);

  // Extras
  final Color border = const Color(0xFF2C2C2C);
  final Color error = const Color(0xFFCF6679);
}
