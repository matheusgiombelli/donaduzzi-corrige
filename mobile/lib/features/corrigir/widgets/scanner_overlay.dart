// lib/features/corrigir/widgets/scanner_overlay.dart
import 'package:flutter/cupertino.dart';

/// Widget de overlay para o scanner de QR Code
/// Mostra uma área demarcada para posicionar o QR Code
class ScannerOverlay extends StatelessWidget {
  final String? message;
  final Color borderColor;
  final double borderRadius;
  final double borderWidth;
  final double scanAreaSize;

  const ScannerOverlay({
    super.key,
    this.message,
    this.borderColor = CupertinoColors.systemGreen,
    this.borderRadius = 16.0,
    this.borderWidth = 4.0,
    this.scanAreaSize = 250.0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fundo escurecido
        Container(
          color: CupertinoColors.black.withValues(alpha: 0.5),
        ),
        // Área de scan transparente
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Área de scan
              Container(
                width: scanAreaSize,
                height: scanAreaSize,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: borderColor,
                    width: borderWidth,
                  ),
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                child: CustomPaint(
                  painter: _CornersPainter(
                    color: borderColor,
                    cornerLength: 30,
                    cornerWidth: borderWidth,
                  ),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: CupertinoColors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    message!,
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Painter customizado para desenhar os cantos arredondados
class _CornersPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double cornerWidth;

  _CornersPainter({
    required this.color,
    required this.cornerLength,
    required this.cornerWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = cornerWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double offset = 0.0;

    // Canto superior esquerdo
    canvas.drawLine(
      Offset(offset, cornerLength),
      Offset(offset, offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, offset),
      Offset(cornerLength, offset),
      paint,
    );

    // Canto superior direito
    canvas.drawLine(
      Offset(size.width - cornerLength, offset),
      Offset(size.width - offset, offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, offset),
      Offset(size.width - offset, cornerLength),
      paint,
    );

    // Canto inferior esquerdo
    canvas.drawLine(
      Offset(offset, size.height - cornerLength),
      Offset(offset, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(cornerLength, size.height - offset),
      paint,
    );

    // Canto inferior direito
    canvas.drawLine(
      Offset(size.width - cornerLength, size.height - offset),
      Offset(size.width - offset, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, size.height - cornerLength),
      Offset(size.width - offset, size.height - offset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Widget de overlay para a captura do gabarito
/// Mostra linhas guias para ajudar no alinhamento
class GabaritoOverlay extends StatelessWidget {
  final String? message;
  final Color guideColor;

  const GabaritoOverlay({
    super.key,
    this.message,
    this.guideColor = CupertinoColors.systemGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Grid de guias
        CustomPaint(
          size: Size.infinite,
          painter: _GridPainter(color: guideColor),
        ),
        // Mensagem
        if (message != null)
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: CupertinoColors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message!,
                  style: const TextStyle(
                    color: CupertinoColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Painter para desenhar o grid de guias
class _GridPainter extends CustomPainter {
  final Color color;

  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..strokeWidth = 1.5;

    // Linhas verticais (terços)
    final verticalSpacing = size.width / 3;
    for (var i = 1; i < 3; i++) {
      final x = verticalSpacing * i;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }

    // Linhas horizontais (terços)
    final horizontalSpacing = size.height / 3;
    for (var i = 1; i < 3; i++) {
      final y = horizontalSpacing * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
