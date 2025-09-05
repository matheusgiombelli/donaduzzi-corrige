// AppColors.dart

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppColors {
  // Light Theme Colors
  static const Color primary = Color(0xFFA90F2E);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color secondary = Color(0xFFF6CDD4);
  static const Color onSecondary = Color(0xFF2B2B2B);

  static const Color background = Color(0xFFF7F7F9);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color text = Color(0xFF2B2B2B);
  static const Color muted = Color(0xFF8C8C8C);

  static const Color border = Color(0xFFE0E0E0);
  static const Color error = Color(0xFFB00020);

  // Dark Theme Colors
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  static const Color textDark = Color(0xFFE0E0E0);
  static const Color mutedDark = Color(0xFFB0B0B0);

  static const Color primaryDarkColor = Color(0xFFB73748);
  static const Color onPrimaryDark = Color(0xFFFFFFFF);

  static const Color secondaryDark = Color(0xFFDAA8B2);
  static const Color onSecondaryDark = Color(0xFF2B2B2B);

  static const Color borderDark = Color(0xFF2C2C2C);
  static const Color errorDark = Color(0xFFCF6679);
}

class AppThemes {
  // Material Themes
  static final ThemeData lightMaterial = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    backgroundColor: AppColors.background,
    cardColor: AppColors.surface,
    errorColor: AppColors.error,
    dividerColor: AppColors.border,
    // Usando ColorScheme para coerência
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      background: AppColors.background,
      onBackground: AppColors.text,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.error,
      onError: AppColors.onPrimary, // ou branco
    ),
    textTheme: const TextTheme(
      // ajuste conforme seu uso
      bodyText1: TextStyle(color: AppColors.text),
      bodyText2: TextStyle(color: AppColors.muted),
      headline1: TextStyle(color: AppColors.text),
      headline2: TextStyle(color: AppColors.text),
      subtitle1: TextStyle(color: AppColors.text),
      subtitle2: TextStyle(color: AppColors.muted),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      iconTheme: IconThemeData(color: AppColors.text),
      titleTextStyle: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w600),
    ),
    // você pode adicionar mais personalizações: botões, ícones, etc.
  );

  static final ThemeData darkMaterial = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryDarkColor,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    backgroundColor: AppColors.backgroundDark,
    cardColor: AppColors.surfaceDark,
    errorColor: AppColors.errorDark,
    dividerColor: AppColors.borderDark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryDarkColor,
      onPrimary: AppColors.onPrimaryDark,
      secondary: AppColors.secondaryDark,
      onSecondary: AppColors.onSecondaryDark,
      background: AppColors.backgroundDark,
      onBackground: AppColors.textDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textDark,
      error: AppColors.errorDark,
      onError: AppColors.onPrimaryDark,
    ),
    textTheme: const TextTheme(
      bodyText1: TextStyle(color: AppColors.textDark),
      bodyText2: TextStyle(color: AppColors.mutedDark),
      headline1: TextStyle(color: AppColors.textDark),
      headline2: TextStyle(color: AppColors.textDark),
      subtitle1: TextStyle(color: AppColors.textDark),
      subtitle2: TextStyle(color: AppColors.mutedDark),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surfaceDark,
      iconTheme: IconThemeData(color: AppColors.textDark),
      titleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.w600),
    ),
  );

  // Cupertino Themes
  static final CupertinoThemeData lightCupertino = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    primaryContrastingColor: AppColors.onPrimary,
    scaffoldBackgroundColor: AppColors.background,
    barBackgroundColor: AppColors.surface,
    textTheme: const CupertinoTextThemeData(
      textStyle: TextStyle(color: AppColors.text),
      actionTextStyle: TextStyle(color: AppColors.primary),
      navTitleTextStyle: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w600),
      navLargeTitleTextStyle: TextStyle(color: AppColors.text, fontSize: 34, fontWeight: FontWeight.bold),
    ),
  );

  static final CupertinoThemeData darkCupertino = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryDarkColor,
    primaryContrastingColor: AppColors.onPrimaryDark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    barBackgroundColor: AppColors.surfaceDark,
    textTheme: const CupertinoTextThemeData(
      textStyle: TextStyle(color: AppColors.textDark),
      actionTextStyle: TextStyle(color: AppColors.primaryDarkColor),
      navTitleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.w600),
      navLargeTitleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 34, fontWeight: FontWeight.bold),
    ),
  );
}

// ================
// Exemplo de uso no main.dart
// ================

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Meu App',
//       theme: AppThemes.lightMaterial,
//       darkTheme: AppThemes.darkMaterial,
//       themeMode: ThemeMode.system, // ou controlar via preferência do usuário
//       home: MyHomePage(),
//   );
// }
