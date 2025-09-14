import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'app.dart';

void main() async {
  // Garante que o Flutter esteja inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Configurações de orientação (opcional - ajuste conforme necessário)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configuração da barra de status e navegação (opcional)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: CupertinoColors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: CupertinoColors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Inicia o aplicativo
  runApp(const DonaduzziCorrigeApp());
}