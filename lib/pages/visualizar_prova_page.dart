import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class VisualizarProvaPage extends StatelessWidget {
  static const route = '/visualizar';
  VisualizarProvaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prova = (ModalRoute.of(context)?.settings.arguments as String?) ?? 'Prova A';
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text('Visualizar • $prova')),
      child: const SafeArea(
        child: Center(
          child: Text('Visualização de PDF indisponível no Web.'),
        ),
      ),
    );
  }
}
