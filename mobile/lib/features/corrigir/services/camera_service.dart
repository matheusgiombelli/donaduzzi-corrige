// lib/features/corrigir/services/camera_service.dart
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

/// Service para gerenciar câmera e captura de imagens
class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  CameraController? get controller => _controller;

  /// Verifica e solicita permissão de câmera
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Verifica status da permissão de câmera
  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// Inicializa a câmera
  Future<bool> initializeCamera({
    ResolutionPreset resolution = ResolutionPreset.high,
    CameraLensDirection direction = CameraLensDirection.back,
  }) async {
    try {
      // Verifica permissão
      final hasPermission = await checkCameraPermission();
      if (!hasPermission) {
        final granted = await requestCameraPermission();
        if (!granted) {
          return false;
        }
      }

      // Obtém câmeras disponíveis
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        return false;
      }

      // Seleciona a câmera baseada na direção desejada
      final camera = _cameras.firstWhere(
        (cam) => cam.lensDirection == direction,
        orElse: () => _cameras.first,
      );

      // Inicializa o controller
      _controller = CameraController(
        camera,
        resolution,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      _isInitialized = true;

      return true;
    } catch (e) {
      _isInitialized = false;
      return false;
    }
  }

  /// Captura uma imagem
  Future<File?> captureImage() async {
    if (!_isInitialized || _controller == null) {
      return null;
    }

    try {
      final XFile imageFile = await _controller!.takePicture();
      return File(imageFile.path);
    } catch (e) {
      return null;
    }
  }

  /// Salva a imagem em um diretório permanente
  Future<File?> saveImage(File tempFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'gabarito_$timestamp.jpg';
      final savedPath = '${directory.path}/$fileName';

      final savedFile = await tempFile.copy(savedPath);
      return savedFile;
    } catch (e) {
      return null;
    }
  }

  /// Alterna o flash
  Future<void> toggleFlash({required bool enable}) async {
    if (!_isInitialized || _controller == null) {
      return;
    }

    try {
      await _controller!.setFlashMode(
        enable ? FlashMode.torch : FlashMode.off,
      );
    } catch (e) {
      // Ignorar erro se o dispositivo não suportar flash
    }
  }

  /// Libera recursos da câmera
  Future<void> dispose() async {
    if (_controller != null) {
      await _controller!.dispose();
      _controller = null;
      _isInitialized = false;
    }
  }
}

/// Service para processar a imagem do gabarito (mock)
class GabaritoProcessingService {
  /// Processa a imagem e detecta as respostas (mock)
  Future<List<String>> processGabaritoImage(File imageFile) async {
    // Simulação de processamento
    await Future.delayed(const Duration(seconds: 2));

    // Por enquanto, retorna respostas mockadas
    // No futuro, isso será substituído por:
    // - Chamada para API backend que processa a imagem
    // - OCR/ML para detectar as marcações
    return List.generate(
      10,
      (i) => ['A', 'B', 'C', 'D', 'E'][i % 5],
    );
  }

  /// Valida se a imagem tem qualidade suficiente para processamento (mock)
  Future<bool> validateImageQuality(File imageFile) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Mock: sempre retorna true
    // No futuro, implementar validação real:
    // - Verificar resolução mínima
    // - Verificar foco
    // - Verificar iluminação
    return true;
  }
}
