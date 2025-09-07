// lib/features/corrigir/pages/corrigir_tab.dart
import 'package:flutter/cupertino.dart';
import '../../../core/app_colors.dart';
import 'corrigir_analise_page.dart';
import '../../home/pages/corrigir_resumo_page.dart';

class CorrigirTab extends StatefulWidget {
  const CorrigirTab({super.key});

  @override
  State<CorrigirTab> createState() => _CorrigirTabState();
}

class _CorrigirTabState extends State<CorrigirTab> {
  String? _provaId;
  String? _disciplina;
  List<String> _detectedAnswers = [];
  int _corrects = 0;
  int _totalQuestions = 0;
  bool _analyzing = false;

  Color get _primary => AppColors.primary;
  Color get _soft => _lighten(_primary, .30);

  Color _lighten(Color c, [double amt = .12]) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness + amt).clamp(0.0, 1.0)).toColor();
  }

  Future<void> _mockScan() async {
    setState(() => _analyzing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() {
      _provaId = '#000123';
      _disciplina = 'Matéria A';
      _detectedAnswers = List.generate(10, (i) => ['A', 'B', 'C', 'D', 'E'][i % 5]);
      _totalQuestions = _detectedAnswers.length;
      _corrects = 7;
      _analyzing = false;
    });
    _showMsg('Scan (mock) concluído — ${_totalQuestions} respostas detectadas.');
  }

  Future<void> _mockImport() async {
    setState(() => _analyzing = true);
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() {
      _provaId = '#000999';
      _disciplina = 'Matéria B';
      _detectedAnswers = List.generate(8, (i) => ['C', 'C', 'B', 'A', 'E', 'C', 'B', 'A'][i]);
      _totalQuestions = _detectedAnswers.length;
      _corrects = 6;
      _analyzing = false;
    });
    _showMsg('Import (mock) concluído — ${_totalQuestions} respostas detectadas.');
  }

  Future<void> _mockAnalyze() async {
    if (_detectedAnswers.isEmpty) {
      _showMsg('Faça um scan ou importação antes de analisar.');
      return;
    }

    setState(() => _analyzing = true);
    await Future.delayed(const Duration(milliseconds: 600));

    // Navega para tela de análise (subtela)
    await Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => CorrigirAnalisePage(
          provaId: _provaId ?? '—',
          disciplina: _disciplina ?? '—',
          detectedAnswers: List<String>.from(_detectedAnswers),
        ),
      ),
    );

    setState(() => _analyzing = false);
  }

  // NOVO: Botão Avançar (leva para análise) — separado do "Analisar" circular
  void _avancar() {
    if (_detectedAnswers.isEmpty) {
      _showMsg('Faça um scan ou importação antes de avançar.');
      return;
    }
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => CorrigirAnalisePage(
          provaId: _provaId ?? '—',
          disciplina: _disciplina ?? '—',
          detectedAnswers: List<String>.from(_detectedAnswers),
        ),
      ),
    );
  }

  void _finalizar() {
    if (_detectedAnswers.isEmpty) {
      _showMsg('Nenhum scan/import realizado. Escaneie ou importe antes de finalizar.');
      return;
    }
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => CorrigirResumoPage(
          provaId: _provaId ?? '—',
          disciplina: _disciplina ?? '—',
          detectedAnswers: _detectedAnswers,
          corrects: _corrects,
          totalQuestions: _totalQuestions,
        ),
      ),
    );
  }

  void _showMsg(String text) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        content: Text(text),
        actions: [
          CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Correção de Provas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Scanner / Importar — mock (Web)', style: TextStyle(color: CupertinoColors.systemGrey.withOpacity(.9))),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _previewCard() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _soft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _primary.withOpacity(.18)),
      ),
      child: Column(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: Center(child: Icon(CupertinoIcons.doc_on_doc, color: _primary.withOpacity(.75), size: 48)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Prova: ${_provaId ?? "—"}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Disciplina: ${_disciplina ?? "—"}'),
                ]),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statBubble('Acertos', '$_corrects', color: _primary),
                  const SizedBox(height: 8),
                  _statBubble('Erros', '${_totalQuestions - _corrects}', color: CupertinoColors.systemGrey),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBubble(String label, String value, {required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
      child: Text('$label: $value', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
    );
  }

  Widget _actionButtons() {
    Widget circleButton({required VoidCallback onTap, required IconData icon, required String label, Color? bg}) {
      return Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: bg ?? CupertinoColors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [BoxShadow(color: Color(0x16000000), blurRadius: 6, offset: Offset(0, 4))],
                border: Border.all(color: _primary.withOpacity(.12)),
              ),
              child: Center(child: Icon(icon, color: _primary, size: 28)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(width: 80, child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        circleButton(onTap: _mockImport, icon: CupertinoIcons.arrow_down_doc, label: 'Importar', bg: const Color(0x00000000)),
        circleButton(onTap: _mockScan, icon: CupertinoIcons.camera_fill, label: 'Escanear', bg: _primary),
        circleButton(onTap: _mockAnalyze, icon: CupertinoIcons.play_arrow_solid, label: 'Analisar', bg: const Color(0x00000000)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    // usamos ListView + uma área inferior com o botão "Avançar" fixo (SafeArea)
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(),
              _previewCard(),
              _actionButtons(),
              // espaçamento extra para que a lista não fique escondida pelo botão
              const SizedBox(height: 28),
            ],
          ),
        ),

        // Botão Avançar fixo inferior (respeita SafeArea)
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: CupertinoColors.systemBackground,
            child: Row(
              children: [
                Expanded(
                  child: CupertinoButton.filled(
                    onPressed: _analyzing ? null : _avancar,
                    child: const Text('Avançar'),
                  ),
                ),
                const SizedBox(width: 12),
                // botão Finalizar (opcional, se precisar)
                CupertinoButton(
                  onPressed: _finalizar,
                  child: const Text('Finalizar'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}