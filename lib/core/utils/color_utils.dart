import 'package:flutter/painting.dart';

/// Utilitários para manipulação de cores
class ColorUtils {
  /// Escurece uma cor em uma quantidade especificada
  ///
  /// [color] - A cor base
  /// [amount] - Quantidade de escurecimento (0.0 a 1.0), padrão 0.12
  static Color darken(Color color, [double amount = 0.12]) {
    final hsl = HSLColor.fromColor(color);
    final darker = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return darker.toColor();
  }

  /// Clareia uma cor em uma quantidade especificada
  ///
  /// [color] - A cor base
  /// [amount] - Quantidade de clareamento (0.0 a 1.0), padrão 0.12
  static Color lighten(Color color, [double amount = 0.12]) {
    final hsl = HSLColor.fromColor(color);
    final lighter = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return lighter.toColor();
  }
}
