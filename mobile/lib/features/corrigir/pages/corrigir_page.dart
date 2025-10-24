// lib/features/corrigir/pages/corrigir_page.dart
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';

import 'package:donaduzzi_corrige/core/theme/theme_extensions.dart';
import '../services/camera_service.dart';
import '../widgets/capture_button.dart';

class CorrigirPage extends ConsumerStatefulWidget {
  const CorrigirPage({super.key});

  @override
  ConsumerState<CorrigirPage> createState() => _CorrigirPageState();
}

class _CorrigirPageState extends ConsumerState<CorrigirPage> {
  final CameraService _cameraService = CameraService();
  final GabaritoProcessingService _processingService = GabaritoProcessingService();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isInitialized = false;
  bool _isFlashOn = false;
  File? _capturedImage;
  bool _isProcessing = false;

  // Resultados
  int _totalQuestions = 0;
  int _corrects = 0;
  int _errors = 0;
  List<String> _detectedAnswers = [];

  @override
  void initState() {
    super.initState();
    // Não inicializar câmera na web
    if (!kIsWeb) {
      _initializeCamera();
    } else {
      // Para web, marca como "inicializado" mas sem câmera real
      setState(() => _isInitialized = true);
    }
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      _cameraService.dispose();
    }
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    final success = await _cameraService.initializeCamera(
      resolution: ResolutionPreset.high,
    );

    if (mounted) {
      setState(() => _isInitialized = success);
    }
  }

  Future<void> _captureAndAnalyze() async {
    if (!_isInitialized || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      File? image;

      if (kIsWeb) {
        // Para web/desktop: usa image picker ou simula
        final pickedFile = await _imagePicker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1920,
          maxHeight: 1080,
        );

        if (pickedFile != null) {
          image = File(pickedFile.path);
        } else {
          // Se o usuário cancelar, apenas simula uma captura (mock para testes)
          setState(() => _isProcessing = false);
          await _simulateCapture();
          return;
        }
      } else {
        // Para mobile: usa a câmera do service
        image = await _cameraService.captureImage();
      }

      if (image == null || !mounted) {
        setState(() => _isProcessing = false);
        return;
      }

      setState(() => _capturedImage = image);

      // Processa a imagem (mock)
      final answers = await _processingService.processGabaritoImage(image);

      if (!mounted) return;

      // Calcula estatísticas
      final gabarito = List.generate(
        answers.length,
        (i) => ['A', 'B', 'C', 'D', 'E'][i % 5],
      );

      var corrects = 0;
      for (var i = 0; i < answers.length; i++) {
        if (i < gabarito.length && answers[i].toUpperCase() == gabarito[i]) {
          corrects++;
        }
      }

      setState(() {
        _detectedAnswers = answers;
        _totalQuestions = answers.length;
        _corrects = corrects;
        _errors = _totalQuestions - corrects;
        _isProcessing = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Erro ao processar imagem. Tente novamente.');
      }
    }
  }

  /// Simula uma captura para testes (mock - web/desktop)
  Future<void> _simulateCapture() async {
    setState(() => _isProcessing = true);

    // Simula processamento
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Gera resultados mockados
    final answers = List.generate(10, (i) => ['A', 'B', 'C', 'D', 'E'][i % 5]);
    final gabarito = List.generate(10, (i) => ['A', 'B', 'C', 'D', 'E'][i % 5]);

    var corrects = 0;
    for (var i = 0; i < answers.length; i++) {
      if (answers[i] == gabarito[i]) corrects++;
    }

    setState(() {
      _detectedAnswers = answers;
      _totalQuestions = answers.length;
      _corrects = corrects;
      _errors = _totalQuestions - corrects;
      _isProcessing = false;
      // Marca como se tivesse capturado (para exibir resultados)
      _capturedImage = File('mock_image.jpg'); // Arquivo mock
    });
  }

  Future<void> _toggleFlash() async {
    final newState = !_isFlashOn;
    await _cameraService.toggleFlash(enable: newState);
    setState(() => _isFlashOn = newState);
  }

  void _resetScan() {
    setState(() {
      _capturedImage = null;
      _detectedAnswers = [];
      _totalQuestions = 0;
      _corrects = 0;
      _errors = 0;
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

  Widget _buildCameraView() {
    final colors = ref.colors;

    if (!_isInitialized) {
      return Container(
        color: colors.background,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CupertinoActivityIndicator(radius: 16),
              const SizedBox(height: 16),
              Text(
                'Inicializando câmera...',
                style: TextStyle(color: colors.text, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Preview da câmera em tela cheia (ou placeholder para web)
        Positioned.fill(
          child: kIsWeb
              ? Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.primary.withValues(alpha: 0.2),
                        colors.background,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          PhosphorIconsRegular.camera,
                          size: 80,
                          color: colors.primary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Modo Web',
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Toque no botão para simular captura',
                          style: TextStyle(
                            color: colors.muted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : CameraPreview(_cameraService.controller!),
        ),

        // Overlay escuro com instruções
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CupertinoColors.black.withValues(alpha: 0.7),
                  CupertinoColors.black.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Text(
                    'Correção de Provas',
                    style: TextStyle(
                      color: colors.surface,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Posicione o gabarito na área da câmera',
                    style: TextStyle(
                      color: colors.surface.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Botão de flash (apenas para mobile)
        if (!kIsWeb)
          Positioned(
            top: 80,
            right: 20,
            child: SafeArea(
              child: FlashToggleButton(
                isFlashOn: _isFlashOn,
                onToggle: _toggleFlash,
              ),
            ),
          ),

        // Botão de captura na parte inferior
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
            child: SafeArea(
              top: false,
              child: Center(
                child: _isProcessing
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CupertinoActivityIndicator(
                            color: CupertinoColors.white,
                            radius: 16,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Processando...',
                            style: TextStyle(
                              color: colors.surface,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    : CaptureButton(
                        onPressed: _captureAndAnalyze,
                        primaryColor: colors.primary,
                        size: 72,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView() {
    final colors = ref.colors;
    final percentage = _totalQuestions > 0
        ? ((_corrects / _totalQuestions) * 100).round()
        : 0;

    return Container(
      color: colors.background,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.border, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Resultado da Correção',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _resetScan,
                    child: Icon(
                      PhosphorIconsRegular.arrowCounterClockwise,
                      color: colors.primary,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            // Conteúdo rolável
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Imagem capturada (apenas se não for mock)
                  if (_capturedImage != null && !kIsWeb) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        _capturedImage!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Ícone de sucesso para web (ao invés da imagem)
                  if (kIsWeb) ...[
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(
                          PhosphorIconsRegular.checkCircle,
                          size: 64,
                          color: CupertinoColors.systemGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Aproveitamento
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.text.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Aproveitamento',
                          style: TextStyle(
                            fontSize: 14,
                            color: colors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$percentage%',
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Estatísticas
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          '$_totalQuestions',
                          colors.text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Acertos',
                          '$_corrects',
                          CupertinoColors.systemGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Erros',
                          '$_errors',
                          CupertinoColors.systemRed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Respostas detectadas
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.text.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              PhosphorIconsRegular.listChecks,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Respostas Detectadas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: colors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _detectedAnswers.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final answer = entry.value;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colors.primary.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Text(
                                '${idx + 1}. $answer',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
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

  Widget _buildStatCard(String label, String value, Color color) {
    final colors = ref.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colors.text.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.black,
      child: _capturedImage == null
          ? _buildCameraView()
          : _buildResultsView(),
    );
  }
}