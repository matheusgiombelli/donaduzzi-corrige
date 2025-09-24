import 'dart:ui';

/// Classe base abstrata para garantir tipo nas extensões
abstract class AppColorsBase {
  // Principais
  Color get primary;
  Color get primaryVariant;
  Color get secondary;
  Color get callToAction;

  // Fundo e superfícies
  Color get background;
  Color get surface;

  // Texto
  Color get text;
  Color get muted;

  // Extras
  Color get border;
  Color get error;
}

class AppColors {
  static const AppColorsBase light = _LightColors();
  static const AppColorsBase dark = _DarkColors();
}

/// Tema Claro
class _LightColors implements AppColorsBase {
  const _LightColors();

  @override
  Color get primary => const Color(0xFFA90F2E);

  @override
  Color get primaryVariant => const Color(0xFF7C0B22);

  @override
  Color get secondary => const Color(0xFFF6CDD4);

  @override
  Color get callToAction => const Color(0xFFC62828);

  @override
  Color get background => const Color(0xFFF7F7F9);

  @override
  Color get surface => const Color(0xFFFFFFFF);

  @override
  Color get text => const Color(0xFF2B2B2B);

  @override
  Color get muted => const Color(0xFF8C8C8C);

  @override
  Color get border => const Color(0xFFE0E0E0);

  @override
  Color get error => const Color(0xFFB00020);
}

/// Tema Escuro
class _DarkColors implements AppColorsBase {
  const _DarkColors();

  @override
  Color get primary => const Color(0xFFB73748);

  @override
  Color get primaryVariant => const Color(0xFF7C0B22);

  @override
  Color get secondary => const Color(0xFFDAA8B2);

  @override
  Color get callToAction => const Color(0xFFE57373);

  @override
  Color get background => const Color(0xFF121212);

  @override
  Color get surface => const Color(0xFF1E1E1E);

  @override
  Color get text => const Color(0xFFE0E0E0);

  @override
  Color get muted => const Color(0xFFB0B0B0);

  @override
  Color get border => const Color(0xFF2C2C2C);

  @override
  Color get error => const Color(0xFFCF6679);
}