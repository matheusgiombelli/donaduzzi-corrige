import 'package:flutter/cupertino.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/ajustes/pages/ajustes_page.dart';
import 'package:donaduzzi_corrige/features/corrigir/pages/corrigir_page.dart';

/// Shell principal da aplicação após o login.
///
/// Gerencia a navegação por tabs da aplicação usando [AppTabScaffold].
/// Por padrão, abre na tab Home (índice 0).
///
/// Estrutura de navegação:
/// - Tab 0: Home
/// - Tab 1: Provas
/// - Tab 2: Corrigir
/// - Tab 3: Questões
/// - Tab 4: Ajustes
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppTabScaffold(
      defaultTitle: 'Donaduzzi Corrige',
      showNavigationBar: true,
      tabs: [
        // Tab 0 - Home (padrão ao abrir o app)
        TabConfig(
          page: _PlaceholderPage(name: 'Home'),
          icon: PhosphorIconsRegular.house,
          label: 'Home',
          // title: 'Início',
        ),

        // Tab 1 - Provas
        TabConfig(
          page: _PlaceholderPage(name: 'Provas'),
          icon: PhosphorIconsRegular.listChecks,
          label: 'Provas',
        ),

        // Tab 2 - Corrigir
        TabConfig(
          page: CorrigirPage(),
          icon: PhosphorIconsRegular.magnifyingGlass,
          label: 'Corrigir',
        ),

        // Tab 3 - Questões
        TabConfig(
          page: _PlaceholderPage(name: 'Questões'),
          icon: PhosphorIconsRegular.cards,
          label: 'Questões',
        ),

        // Tab 4 - Ajustes
        TabConfig(
          page: AjustesPage(),
          icon: PhosphorIconsRegular.gear,
          label: 'Ajustes',
        ),
      ],
    );
  }
}

/// Widget temporário para representar as páginas das features.
///
/// IMPORTANTE: Substituir pelos widgets reais quando criar as features:
/// - HomePage (em /features/home/pages/home_page.dart)
/// - ProvasPage (em /features/provas/pages/provas_page.dart)
/// - ✅ CorrigirPage (implementado em /features/corrigir/pages/corrigir_page.dart)
/// - QuestoesPage (em /features/questoes/pages/questoes_page.dart)
/// - ✅ AjustesPage (implementado em /features/ajustes/pages/ajustes_page.dart)
class _PlaceholderPage extends StatelessWidget {
  final String name;

  const _PlaceholderPage({required this.name});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            PhosphorIconsRegular.package,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'Página $name',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Substitua este placeholder pela página real',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
