import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/widgets/scaffolds.dart';
import 'package:donaduzzi_corrige/features/ajustes/pages/ajustes_page.dart';
import 'package:donaduzzi_corrige/features/home/pages/home_page.dart';
import 'package:donaduzzi_corrige/features/questoes/pages/questoes_page.dart';

/// Shell principal para coordenadores após o login.
///
/// Gerencia a navegação por tabs específicas para coordenadores usando [AppTabScaffold].
/// Por padrão, abre na tab Home (índice 0).
///
/// Estrutura de navegação (COORDENADOR):
/// - Tab 0: Home (visão geral, métricas, atalhos)
/// - Tab 1: Disciplinas (gerenciar disciplinas, atribuir professores)
/// - Tab 2: Ajustes (configurações, logout)
///
/// NOTA: A tab Disciplinas usa a mesma QuestoesPage, mas exibe funcionalidades
/// diferentes baseadas nas permissões do usuário (coordenador pode criar/editar/deletar).
class MainShellCoordenador extends ConsumerWidget {
  const MainShellCoordenador({super.key});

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

        // Tab 1 - Disciplinas (gerenciamento completo)
        TabConfig(
          page: QuestoesPage(),
          icon: PhosphorIconsRegular.books,
          label: 'Disciplinas',
        ),

        // Tab 2 - Ajustes
        TabConfig(
          page: AjustesPage(),
          icon: PhosphorIconsRegular.gear,
          label: 'Ajustes',
        ),
      ],
    );
  }
}
