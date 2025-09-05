import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdfx/pdfx.dart';
import 'package:flutter/services.dart' show rootBundle;
 // remova se não quiser usar

void main() {
  runApp(const DonaduzziCorrigeApp());
}

/// Paleta inspirada no Figma:
/// Primária: bordô/vermelho (#A90F2E)
/// Primária Dark: (#7C0B22)
/// Secundária (rosa claro): (#F6CDD4)
/// Fundo: (#F7F7F9)
class AppColors {
  static const primary = Color(0xFFA90F2E);
  static const primaryDark = Color(0xFF7C0B22);
  static const secondary = Color(0xFFF6CDD4);
  static const bg = Color(0xFFF7F7F9);
  static const text = Color(0xFF2B2B2B);
  static const muted = Color(0xFF8C8C8C);
}

class DonaduzziCorrigeApp extends StatelessWidget {
  const DonaduzziCorrigeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseText = GoogleFonts.poppins(); // troque a fonte se quiser
    return MaterialApp(
      title: 'Donaduzzi Corrige',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: Colors.white,
          background: AppColors.bg,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: TextTheme(
          titleLarge: baseText.copyWith(
            fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.text,
          ),
          titleMedium: baseText.copyWith(
            fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text,
          ),
          bodyLarge: baseText.copyWith(fontSize: 16, color: AppColors.text),
          bodyMedium: baseText.copyWith(fontSize: 14, color: AppColors.text),
          labelLarge: baseText.copyWith(fontWeight: FontWeight.w600),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.secondary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.secondary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 2,
        ),
      ),
      // Rotas nomeadas
      initialRoute: LoginPage.route,
      routes: {
        LoginPage.route: (_) => const LoginPage(),
        HomePage.route: (_) => const HomePage(),
        PeriodoTurmaPage.route: (_) => const PeriodoTurmaPage(),
        AvaliacoesPage.route: (_) => const AvaliacoesPage(),
        VisualizarProvaPage.route: (_) => const VisualizarProvaPage(),
        CriarProvaPage.route: (_) => const CriarProvaPage(),
        CorrigirGabaritoPage.route: (_) => const CorrigirGabaritoPage(),
        EstatisticasPage.route: (_) => const EstatisticasPage(),
      },
    );
  }
}

/// Drawer lateral usado em (quase) todas as telas autenticadas
class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.home_rounded),
              title: const Text('Início'),
              onTap: () => Navigator.pushReplacementNamed(context, HomePage.route),
            ),
            ListTile(
              leading: const Icon(Icons.assignment_rounded),
              title: const Text('Criar Prova'),
              onTap: () => Navigator.pushNamed(context, CriarProvaPage.route),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_rounded),
              title: const Text('Corrigir Gabarito'),
              onTap: () => Navigator.pushNamed(context, CorrigirGabaritoPage.route),
            ),
            ListTile(
              leading: const Icon(Icons.bar_chart_rounded),
              title: const Text('Estatísticas'),
              onTap: () => Navigator.pushNamed(context, EstatisticasPage.route),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.primary),
              title: const Text('Sair'),
              onTap: () => Navigator.pushNamedAndRemoveUntil(
                context, LoginPage.route, (route) => false),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- LOGIN ----------
class LoginPage extends StatefulWidget {
  static const route = '/login';
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() => loading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // mock
    setState(() => loading = false);
    // TODO: integrar com seu backend de autenticação
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, HomePage.route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Placeholder de logo
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: AppColors.secondary, borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.checklist_rounded, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                Text('Donaduzzi Corrige',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: AppColors.primary)),
                const SizedBox(height: 18),
                TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                TextField(
                  controller: senha,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : _entrar,
                    child: loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Entrar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ---------- HOME: MATÉRIAS ----------
class HomePage extends StatelessWidget {
  static const route = '/home';
  const HomePage({super.key});

  void _abrirAjuda(BuildContext context, String titulo, String texto) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materias = const ['Matéria A', 'Matéria B', 'Matéria C', 'Matéria D'];
    return Scaffold(
      appBar: AppBar(title: const Text('Início')),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Selecione a matéria', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ...materias.map((m) => _MateriaCard(
                titulo: m,
                onOpen: () => Navigator.pushNamed(context, PeriodoTurmaPage.route, arguments: m),
                onHelp: () => _abrirAjuda(context, 'Ajuda - $m',
                    'Aqui você vê as turmas/ períodos desta matéria e acessa as avaliações.'),
              )),
        ],
      ),
    );
  }
}

class _MateriaCard extends StatelessWidget {
  final String titulo;
  final VoidCallback onOpen;
  final VoidCallback onHelp;
  const _MateriaCard({required this.titulo, required this.onOpen, required this.onHelp});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_book_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(titulo, style: Theme.of(context).textTheme.titleMedium),
              ),
              IconButton(
                icon: const Icon(Icons.help_outline_rounded, color: AppColors.muted),
                onPressed: onHelp,
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: onOpen,
                child: const Text('Abrir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------- PERÍODO / TURMA ----------
class PeriodoTurmaPage extends StatelessWidget {
  static const route = '/periodo';
  const PeriodoTurmaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final materia = ModalRoute.of(context)!.settings.arguments as String? ?? 'Matéria A';
    final turmas = const ['Período/Turma A', 'Período/Turma B', 'Período/Turma C', 'Período/Turma D'];

    void abrirAjuda() {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text('Ajuda'),
          content: Text('Escolha um período/turma para ver as avaliações disponíveis.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(materia)),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text('Períodos/Turmas', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(onPressed: abrirAjuda, icon: const Icon(Icons.help_outline_rounded)),
            ],
          ),
          const SizedBox(height: 8),
          ...turmas.map((t) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.group_rounded, color: AppColors.primary),
                  title: Text(t),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.pushNamed(context, AvaliacoesPage.route, arguments: t),
                ),
              )),
        ],
      ),
    );
  }
}

/// ---------- LISTA DE AVALIAÇÕES ----------
class AvaliacoesPage extends StatelessWidget {
  static const route = '/avaliacoes';
  const AvaliacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final turma = ModalRoute.of(context)!.settings.arguments as String? ?? 'Período/Turma A';
    final provas = const ['Prova A', 'Prova B', 'Prova C', 'Prova D'];

    void abrirAjuda() {
      showDialog(
        context: context,
        builder: (_) => const AlertDialog(
          title: Text('Ajuda'),
          content: Text('Selecione uma prova para visualizar, corrigir ou consultar estatísticas.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Avaliações • $turma')),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text('Provas', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(onPressed: abrirAjuda, icon: const Icon(Icons.help_outline_rounded)),
            ],
          ),
          const SizedBox(height: 8),
          ...provas.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(p),
                  subtitle: const Text('Última modificação: hoje (mock)'),
                  leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                  trailing: Wrap(spacing: 6, children: [
                    IconButton(
                      tooltip: 'Visualizar prova',
                      onPressed: () => Navigator.pushNamed(context, VisualizarProvaPage.route, arguments: p),
                      icon: const Icon(Icons.visibility_rounded),
                    ),
                    IconButton(
                      tooltip: 'Estatísticas',
                      onPressed: () => Navigator.pushNamed(context, EstatisticasPage.route, arguments: p),
                      icon: const Icon(Icons.bar_chart_rounded),
                    ),
                  ]),
                ),
              )),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova Prova'),
        onPressed: () => Navigator.pushNamed(context, CriarProvaPage.route),
      ),
    );
  }
}

/// ---------- VISUALIZAR PROVA (PDF MOCK) ----------
class VisualizarProvaPage extends StatefulWidget {
  static const route = '/visualizar';
  const VisualizarProvaPage({super.key});

  @override
  State<VisualizarProvaPage> createState() => _VisualizarProvaPageState();
}

class _VisualizarProvaPageState extends State<VisualizarProvaPage> {
  PdfControllerPinch? _pdf;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPdf();
  }

  Future<void> _initPdf() async {
    const assetPath = 'assets/pdfs/prova_a.pdf';
    try {
      // checa se o asset existe (para mostrar mensagem amigável caso não exista)
      await rootBundle.load(assetPath);

      // pdfx 2.9.2 espera Future<PdfDocument> -> NÃO use await aqui:
      _pdf = PdfControllerPinch(
        document: PdfDocument.openAsset(assetPath),
      );
    } catch (e) {
      _error = 'Não foi possível abrir $assetPath.\n'
               'Confirme o arquivo e o bloco assets no pubspec.yaml.';
    } finally {
      if (mounted) setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prova = ModalRoute.of(context)!.settings.arguments as String? ?? 'Prova A';
    return Scaffold(
      appBar: AppBar(title: Text('Visualizar • $prova')),
      drawer: const MainDrawer(),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : (_error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : PdfViewPinch(controller: _pdf!)),
    );
  }
}



/// ---------- CRIAR PROVA ----------
class CriarProvaPage extends StatefulWidget {
  static const route = '/criar';
  const CriarProvaPage({super.key});

  @override
  State<CriarProvaPage> createState() => _CriarProvaPageState();
}

class _CriarProvaPageState extends State<CriarProvaPage> {
  final desc = TextEditingController();
  final data = TextEditingController();

  @override
  void dispose() {
    desc.dispose();
    data.dispose();
    super.dispose();
  }

  void _salvar() {
    // TODO: enviar ao backend
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prova criada (mock)!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Prova')),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Informações da prova', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: desc, decoration: const InputDecoration(labelText: 'Descrição')),
          const SizedBox(height: 12),
          TextField(controller: data, decoration: const InputDecoration(labelText: 'Data')),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Questões (placeholder)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('Adicione questões objetivas/dissertativas conforme sua regra.'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Adicionar questão'),
                    onPressed: () {}, // TODO
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.save_rounded),
            label: const Text('Salvar'),
            onPressed: _salvar,
          ),
        ],
      ),
    );
  }
}

/// ---------- CORRIGIR GABARITO ----------
class CorrigirGabaritoPage extends StatelessWidget {
  static const route = '/corrigir';
  const CorrigirGabaritoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prova = ModalRoute.of(context)!.settings.arguments as String? ?? 'Prova A';

    Widget _bolinhas() {
      return Wrap(
        spacing: 8,
        children: List.generate(3, (i) => i).map((i) {
          return Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.primary, width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(String.fromCharCode(65 + i), style: const TextStyle(color: AppColors.primary)),
          );
        }).toList(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Corrigir • $prova')),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Gabarito & Correção', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: SizedBox(
              height: 240,
              child: Center(
                child: Text(
                  'Área do gabarito (placeholder)\nAqui entra câmera/scan/arquivo\npara correção automática.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Respostas detectadas (mock)'),
          const SizedBox(height: 6),
          _bolinhas(),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Correção finalizada (mock)!')),
              );
            },
            icon: const Icon(Icons.check_circle_rounded),
            label: const Text('Finalizar correção'),
          ),
        ],
      ),
    );
  }
}

/// ---------- ESTATÍSTICAS ----------
class EstatisticasPage extends StatelessWidget {
  static const route = '/estatisticas';
  const EstatisticasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prova = ModalRoute.of(context)!.settings.arguments as String? ?? 'Prova A';
    return Scaffold(
      appBar: AppBar(title: Text('Estatísticas • $prova')),
      drawer: const MainDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Resumo da Avaliação', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          _StatRow(icon: Icons.people_alt_rounded, label: 'Alunos', value: '35'),
          _StatRow(icon: Icons.check_rounded, label: 'Aprovados', value: '24'),
          _StatRow(icon: Icons.close_rounded, label: 'Reprovados', value: '11'),
          _StatRow(icon: Icons.score_rounded, label: 'Média', value: '7,2'),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Distribuição de Notas', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Container(
                    height: 140,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.secondary,
                    ),
                    alignment: Alignment.center,
                    child: const Text('Gráfico (placeholder)'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
