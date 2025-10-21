// lib/features/corrigir/pages/qr_scanner_page.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/app_page_scaffold.dart';
import '../models/scan_data.dart';
import '../widgets/scanner_overlay.dart';

/// Tela de scanner de QR Code
class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key});

  @override
  ConsumerState<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends ConsumerState<QrScannerPage> {
  MobileScannerController? _scannerController;
  bool _isScanned = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    final String? code = barcode.rawValue;

    if (code == null || code.isEmpty) return;

    setState(() => _isScanned = true);

    // Vibração de feedback
    _vibrate();

    // Processa o QR Code
    _processQrCode(code);
  }

  Future<void> _vibrate() async {
    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        await Vibration.vibrate(duration: 200);
      } else {
        // Fallback para feedback háptico
        await HapticFeedback.mediumImpact();
      }
    } catch (e) {
      // Se vibração falhar, usa feedback háptico
      await HapticFeedback.mediumImpact();
    }
  }

  void _processQrCode(String code) {
    // Aguarda um pouco para o usuário ver o feedback visual
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      try {
        // Tenta parsear o QR Code
        final qrData = QrCodeData.fromQrString(code);

        // Retorna para a tela anterior com os dados
        Navigator.of(context).pop(qrData);
      } catch (e) {
        // Se falhar, mostra erro e permite tentar novamente
        _showError('QR Code inválido. Tente novamente.');
        setState(() => _isScanned = false);
      }
    });
  }

  void _showError(String message) {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Erro'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ref.colors;

    return AppPageScaffold(
      title: 'Escanear QR Code',
      child: Stack(
        children: [
          // Scanner
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
          ),
          // Overlay com área de scan
          ScannerOverlay(
            message: 'Posicione o QR Code dentro da área',
            borderColor: _isScanned
                ? CupertinoColors.systemGreen
                : colors.primary,
          ),
          // Indicador de sucesso
          if (_isScanned)
            Container(
              color: CupertinoColors.systemGreen.withValues(alpha: 0.3),
              child: const Center(
                child: Icon(
                  CupertinoIcons.checkmark_circle_fill,
                  color: CupertinoColors.white,
                  size: 80,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
