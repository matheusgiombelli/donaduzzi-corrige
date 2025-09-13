// lib/core/widgets/app_nav_bar.dart
import 'package:flutter/cupertino.dart';
import '../../core/app_colors.dart';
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
        // ajustes sutis e seguros
        iconSize: 24,
        backgroundColor: CupertinoColors.white,
        activeColor: AppColors.primary,            // mesma cor da sua paleta
        inactiveColor: CupertinoColors.systemGrey, // cinza padrão iOS
        border: const Border(
          top: BorderSide(
            color: Color.fromRGBO(0, 0, 0, 0.08),
            width: 0.6,
          ),
        ),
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
          case 0: return _buildTabContent(const HomePage());
          case 1: return _buildTabContent(const ProvasTab());
          case 2: return _buildTabContent(const CorrigirTab());
          case 3: return _buildTabContent(const QuestoesTabPage());
          case 4: return _buildTabContent(const AjustesPage());
          default: return _buildTabContent(const HomePage());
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
