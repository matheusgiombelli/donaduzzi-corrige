// lib/features/corrigir/pages/gabarito_capture_page.dart
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import 'package:donaduzzi_corrige/core/widgets/app_page_scaffold.dart';
import '../models/scan_data.dart';
import '../services/camera_service.dart';
import '../widgets/capture_button.dart';
import '../widgets/scanner_overlay.dart';

/// Tela de captura do gabarito
class GabaritoCapturedPage extends ConsumerStatefulWidget {
  final QrCodeData qrData;

  const GabaritoCapturedPage({
    super.key,
    required this.qrData,
  });

  @override
  ConsumerState<GabaritoCapturedPage> createState() =>
      _GabaritoCaptureddPageState();
}

class _GabaritoCaptureddPageState extends ConsumerState<GabaritoCapturedPage> {
  final CameraService _cameraService = CameraService();
  bool _isInitialized = false;
  bool _isFlashOn = false;
  File? _capturedImage;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    final success = await _cameraService.initializeCamera(
      resolution: ResolutionPreset.high,
    );

    if (mounted) {
      setState(() => _isInitialized = success);

      if (!success) {
        _showError(
          'Não foi possível acessar a câmera. '
          'Verifique as permissões nas configurações.',
        );
      }
    }
  }

  Future<void> _captureImage() async {
    if (!_isInitialized) return;

    setState(() => _isProcessing = true);

    try {
      final image = await _cameraService.captureImage();
      if (image != null && mounted) {
        setState(() {
          _capturedImage = image;
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Erro ao capturar imagem. Tente novamente.');
      }
    }
  }

  Future<void> _toggleFlash() async {
    final newState = !_isFlashOn;
    await _cameraService.toggleFlash(enable: newState);
    setState(() => _isFlashOn = newState);
  }

  void _retakePhoto() {
    setState(() => _capturedImage = null);
  }

  void _usePhoto() {
    if (_capturedImage == null) return;

    final gabaritoImage = GabaritoImage.fromFile(_capturedImage!);

    // Retorna os dados para a tela anterior
    Navigator.of(context).pop(gabaritoImage);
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

  Widget _buildCameraPreview() {
    final colors = ref.colors;

    if (!_isInitialized) {
      return Container(
        color: CupertinoColors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CupertinoActivityIndicator(
                color: CupertinoColors.white,
                radius: 16,
              ),
              const SizedBox(height: 16),
              Text(
                'Inicializando câmera...',
                style: TextStyle(
                  color: colors.surface,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Preview da câmera
        SizedBox.expand(
          child: CameraPreview(_cameraService.controller!),
        ),
        // Overlay com guias
        const GabaritoOverlay(
          message: 'Alinhe o gabarito com as guias',
        ),
        // Botão de flash
        Positioned(
          top: 16,
          right: 16,
          child: SafeArea(
            child: FlashToggleButton(
              isFlashOn: _isFlashOn,
              onToggle: _toggleFlash,
            ),
          ),
        ),
        // Controles inferiores
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CupertinoColors.black.withValues(alpha: 0.0),
                  CupertinoColors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Center(
              child: _isProcessing
                  ? const CupertinoActivityIndicator(
                      color: CupertinoColors.white,
                      radius: 16,
                    )
                  : CaptureButton(
                      onPressed: _captureImage,
                      primaryColor: colors.primary,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    final colors = ref.colors;

    return Stack(
      children: [
        // Imagem capturada
        SizedBox.expand(
          child: Image.file(
            _capturedImage!,
            fit: BoxFit.contain,
          ),
        ),
        // Controles
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CupertinoColors.black.withValues(alpha: 0.0),
                  CupertinoColors.black.withValues(alpha: 0.8),
                ],
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _retakePhoto,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: CupertinoColors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: CupertinoColors.white,
                            width: 2,
                          ),
                        ),
                        child: const Text(
                          'Tirar Novamente',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: CupertinoColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: _usePhoto,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Usar Esta',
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: 'Capturar Gabarito',
      child: _capturedImage == null
          ? _buildCameraPreview()
          : _buildImagePreview(),
    );
  }
}
