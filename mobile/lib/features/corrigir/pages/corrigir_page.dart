// lib/features/corrigir/pages/corrigir_page.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'corrigir_analise_page.dart';
import '../../home/pages/corrigir_resumo_page.dart';

class CorrigirPage extends ConsumerStatefulWidget {
  const CorrigirPage({super.key});

  @override
  ConsumerState<CorrigirPage> createState() => _CorrigirPageState();
}

class _CorrigirPageState extends ConsumerState<CorrigirPage> {
  String? _provaId;
  String? _disciplina;
  List<String> _detectedAnswers = [];
  int _corrects = 0;
  int _totalQuestions = 0;
  bool _analyzing = false;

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
    _showMsg('Scan (mock) concluído — $_totalQuestions respostas detectadas.');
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
    _showMsg('Import (mock) concluído — $_totalQuestions respostas detectadas.');
  }

  Future<void> _mockAnalyze() async {
    if (_detectedAnswers.isEmpty) {
      _showMsg('Faça um scan ou importação antes de analisar.');
      return;
    }

    setState(() => _analyzing = true);
    await Future.delayed(const Duration(milliseconds: 600));

    // Navega para tela de análise (subtela)
    if (!mounted) return;
    await Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (_) => CorrigirAnalisePage(
          provaId: _provaId ?? '—',
          disciplina: _disciplina ?? '—',
          detectedAnswers: List<String>.from(_detectedAnswers),
        ),
      ),
    );

    if (!mounted) return;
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
    final colors = ref.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Correção de Provas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Scanner / Importar — mock (Web)',
          style: TextStyle(color: colors.muted),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _previewCard() {
    final colors = ref.colors;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: colors.text.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                PhosphorIconsRegular.fileText,
                color: colors.primary.withValues(alpha: 0.75),
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Prova: ${_provaId ?? "—"}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Disciplina: ${_disciplina ?? "—"}',
                      style: TextStyle(color: colors.text),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statBubble('Acertos', '$_corrects', color: colors.primary),
                  const SizedBox(height: 8),
                  _statBubble('Erros', '${_totalQuestions - _corrects}', color: colors.muted),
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
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _actionButtons() {
    final colors = ref.colors;

    Widget circleButton({
      required VoidCallback onTap,
      required IconData icon,
      required String label,
      bool filled = false,
    }) {
      return Column(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: filled ? colors.primary : colors.surface,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: colors.text.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: colors.primary.withValues(alpha: 0.12)),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: filled ? colors.surface : colors.primary,
                  size: 28,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 80,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: colors.text),
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          circleButton(
            onTap: _mockImport,
            icon: PhosphorIconsRegular.arrowLineDown,
            label: 'Importar',
          ),
          circleButton(
            onTap: _mockScan,
            icon: PhosphorIconsRegular.camera,
            label: 'Escanear',
            filled: true,
          ),
          circleButton(
            onTap: _mockAnalyze,
            icon: PhosphorIconsRegular.play,
            label: 'Analisar',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return CupertinoPageScaffold(
      backgroundColor: colors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Lista de conteúdo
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

            // Botão Avançar fixo inferior
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.border, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _analyzing ? null : _avancar,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _analyzing
                              ? colors.primary.withValues(alpha: 0.5)
                              : colors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Avançar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.surface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: _finalizar,
                    child: Text(
                      'Finalizar',
                      style: TextStyle(color: colors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}