import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/ajustes/pages/ajustes_page.dart';
import 'package:donaduzzi_corrige/features/corrigir/pages/corrigir_page.dart';
import 'package:donaduzzi_corrige/features/home/pages/home_page.dart';
import 'package:donaduzzi_corrige/features/prova/pages/provas_page.dart';
import 'package:donaduzzi_corrige/features/questoes/pages/questoes_page.dart';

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
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppTabScaffold(
      defaultTitle: 'Donaduzzi Corrige',
      showNavigationBar: true,
      tabs: [
        // Tab 0 - Home (padrão ao abrir o app)
        TabConfig(
          page: HomePage(),
          icon: PhosphorIconsRegular.house,
          label: 'Home',
        ),

        // Tab 1 - Provas
        TabConfig(
          page: ProvasPage(),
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
          page: QuestoesPage(),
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

