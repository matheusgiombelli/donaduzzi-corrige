import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/routes.dart';

/// Widget raiz do aplicativo
class DonaduzziCorrigeApp extends StatelessWidget {
  const DonaduzziCorrigeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: _AppCore(),
    );
  }
}

/// Core do aplicativo
class _AppCore extends ConsumerStatefulWidget {
  const _AppCore();

  @override
  ConsumerState<_AppCore> createState() => _AppCoreState();
}

class _AppCoreState extends ConsumerState<_AppCore> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setGlobalProviderContainer(ProviderScope.containerOf(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Observa o brightness do tema
    final brightness = ref.brightness;
    // Observa as cores atuais
    final colors = ref.colors;

    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Donaduzzi Corrige',
      theme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: colors.primary,
        primaryContrastingColor: colors.primary,
        scaffoldBackgroundColor: colors.background,
        barBackgroundColor: colors.surface,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(
            color: colors.text,
            fontSize: 16,
            fontFamily: 'Inter',
            inherit: true,
          ),
          navTitleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: colors.text,
            fontFamily: 'Inter',
            inherit: true,
          ),
          tabLabelTextStyle: TextStyle(
            fontSize: 12,
            color: colors.muted,
            fontFamily: 'Inter',
            inherit: true,
          ),
          actionTextStyle: TextStyle(
            color: colors.callToAction,
            fontFamily: 'Inter',
            inherit: true,
          ),
        ),
      ),
      initialRoute: AppRoutes.initial,
      onGenerateRoute: onGenerateRoute,
    );
  }
}