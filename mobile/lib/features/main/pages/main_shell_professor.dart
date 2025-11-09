import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/ajustes/pages/ajustes_page.dart';
import 'package:donaduzzi_corrige/features/corrigir/pages/corrigir_page.dart';
import 'package:donaduzzi_corrige/features/home/pages/home_page.dart';
import 'package:donaduzzi_corrige/features/prova/pages/provas_page.dart';
import 'package:donaduzzi_corrige/features/questoes/pages/questoes_page.dart';

/// Shell principal para professores após o login.
///
/// Gerencia a navegação por tabs específicas para professores usando [AppTabScaffold].
/// Por padrão, abre na tab Home (índice 0).
///
/// Estrutura de navegação (PROFESSOR):
/// - Tab 0: Home (visão geral, atalhos)
/// - Tab 1: Provas (criar, visualizar provas)
/// - Tab 2: Corrigir (corrigir provas dos alunos)
/// - Tab 3: Questões (banco de questões das disciplinas)
/// - Tab 4: Ajustes (configurações, logout)
class MainShellProfessor extends ConsumerWidget {
  const MainShellProfessor({super.key});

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

        // Tab 3 - Questões (banco de questões das disciplinas do professor)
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
