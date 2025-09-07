import 'package:flutter/cupertino.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/ajustes/pages/ajustes_page.dart';
import '../../features/provas/pages/provas_tab.dart';
import '../../features/questoes/questoes_tab.dart';
import '../../features/corrigir/pages/corrigir_tab.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.square_list), label: "Provas"),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.doc_text_search), label: "Corrigir"),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.collections), label: "Questoes"),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.settings), label: "Ajustes"),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return _buildTabContent(HomePage());
          case 1:
            return _buildTabContent(ProvasTab());
          case 2:
            return _buildTabContent(CorrigirTab());
          case 3:
            return _buildTabContent(QuestoesTabPage());
          case 4:
            return _buildTabContent(AjustesPage());
          default:
            return _buildTabContent(HomePage());
        }
      },
    );
  }

  CupertinoTabView _buildTabContent(Widget child) {
    return CupertinoTabView(
      builder: (_) => CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text("Donaduzzi Corrige"),
        ),
        child: child,
      ),
    );
  }
}
