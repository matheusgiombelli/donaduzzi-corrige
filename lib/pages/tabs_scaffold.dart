import 'package:flutter/cupertino.dart';
import '../core/app_colors.dart';
import '../core/app_nav.dart';

// abas principais
import 'home_page.dart';
import 'provas_tab.dart';
import 'corrigir_tab.dart';
import 'questoes_tab.dart';
import 'configuracoes_tab.dart';

// rotas internas
import 'periodo_turma_page.dart';
import 'avaliacoes_page.dart';
import 'visualizar_prova_page.dart';
import 'corrigir_resumo_page.dart';
import 'criar_questao_page.dart';
import 'importar_questao_page.dart';

class TabsScaffold extends StatefulWidget {
  const TabsScaffold({super.key});
  @override
  State<TabsScaffold> createState() => _TabsScaffoldState();
}

class _TabsScaffoldState extends State<TabsScaffold> {
  static final Map<String, WidgetBuilder> routes = {
    PeriodoTurmaPage.route: (_) => PeriodoTurmaPage(),
    AvaliacoesPage.route: (_) => AvaliacoesPage(),
    VisualizarProvaPage.route: (_) => VisualizarProvaPage(),
    CorrigirResumoPage.route: (_) => CorrigirResumoPage(),
    CriarQuestaoPage.route: (_) => CriarQuestaoPage(),
    ImportarQuestaoPage.route: (_) => ImportarQuestaoPage(),
  };

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      controller: AppNav.tabController,
      // NÃO use const aqui
      tabBar: CupertinoTabBar(
        backgroundColor: CupertinoColors.white,
        activeColor: AppColors.primary,
        inactiveColor: AppColors.muted,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.house),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.square_list),
            label: 'Provas',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.checkmark_seal),
            label: 'Corrigir',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.list_bullet),
            label: 'Questões',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.gear_alt),
            label: 'Config.',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        Widget child;
        switch (index) {
          case 0:
            child = HomePage();
            break;
          case 1:
            child = ProvasTab();
            break;
          case 2:
            child = CorrigirTab();
            break;
          case 3:
            child = QuestoesTab();
            break;
          default:
            child = ConfiguracoesTab();
        }
        return CupertinoTabView(
          routes: routes,
          builder: (_) => _NavShell(child: child),
        );
      },
    );
  }
}

class _NavShell extends StatelessWidget {
  final Widget child;
  const _NavShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Donaduzzi Corrige'),
        backgroundColor: CupertinoColors.white,
        border: Border(
          bottom: BorderSide(color: CupertinoColors.separator, width: 0),
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}
