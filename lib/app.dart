import 'package:flutter/cupertino.dart';
import 'core/app_colors.dart';
import 'core/routes.dart';

class DonaduzziCorrigeApp extends StatelessWidget {
  const DonaduzziCorrigeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      title: 'Donaduzzi Corrige',
      theme: const CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: AppColors.primary,
        primaryContrastingColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.bg,
        barBackgroundColor: CupertinoColors.white,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(color: AppColors.text, fontSize: 16, inherit: true),
          navTitleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
            inherit: true,
          ),
          tabLabelTextStyle: TextStyle(fontSize: 12, color: AppColors.muted, inherit: true),
          actionTextStyle: TextStyle(color: AppColors.primary, inherit: true),
        ),
      ),
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
