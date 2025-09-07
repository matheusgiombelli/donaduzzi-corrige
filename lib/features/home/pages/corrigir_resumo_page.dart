// lib/features/home/pages/corrigir_resumo_page.dart
import 'package:flutter/cupertino.dart';
import '../../../core/app_colors.dart';

class CorrigirResumoPage extends StatelessWidget {
  final String provaId;
  final String disciplina;
  final List<String> detectedAnswers;
  final int corrects;
  final int totalQuestions;

  const CorrigirResumoPage({
    super.key,
    this.provaId = '—',
    this.disciplina = '—',
    this.detectedAnswers = const [],
    this.corrects = 0,
    this.totalQuestions = 0,
  });

  Color _lighten(Color c, [double amt = .16]) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness + amt).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final soft = _lighten(primary, .28);
    final percent = totalQuestions == 0 ? '0' : (corrects / totalQuestions * 100).toStringAsFixed(0);

    Widget pill(String text) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: primary.withOpacity(.18)),
        ),
        child: Text(text, style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
      );
    }

    Widget statBubble(String label, String value, {Color? color}) {
      final c = color ?? primary;
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: c.withOpacity(.12), borderRadius: BorderRadius.circular(18)),
            child: Text(value, style: TextStyle(color: c, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12, color: CupertinoColors.systemGrey)),
        ],
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Voltar',
        middle: const Text('Resumo da Correção'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            pill('MATRIA: $disciplina'),
            pill('MODELO PROVA: Dissertativa / Objetiva'),
            pill('TIPO PROVA: A'),
            pill('QUANTIA DE QUESTÕES: $totalQuestions'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                statBubble('ACERTOS', '$corrects', color: primary),
                statBubble('ERROS', '${totalQuestions - corrects}', color: CupertinoColors.systemGrey),
                statBubble('NOTA', '$percent', color: _lighten(primary, -.05)),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Respostas detectadas:', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: detectedAnswers
                  .map((a) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: primary.withOpacity(.08), borderRadius: BorderRadius.circular(8)),
                        child: Text(a, style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),
            CupertinoButton.filled(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Concluir correção'),
            ),
            const SizedBox(height: 12),
            CupertinoButton(
              color: CupertinoColors.systemGrey.withOpacity(.12),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Voltar'),
            ),
          ],
        ),
      ),
    );
  }
}