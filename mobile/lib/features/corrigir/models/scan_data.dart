// lib/features/corrigir/models/scan_data.dart
import 'dart:io';

/// Modelo para armazenar dados do QR Code escaneado
class QrCodeData {
  final String provaId;
  final String disciplina;
  final String? turma;
  final String? aluno;
  final DateTime scannedAt;

  const QrCodeData({
    required this.provaId,
    required this.disciplina,
    this.turma,
    this.aluno,
    required this.scannedAt,
  });

  /// Cria uma instância a partir de dados mockados
  factory QrCodeData.mock() {
    return QrCodeData(
      provaId: '#${DateTime.now().millisecondsSinceEpoch % 100000}',
      disciplina: 'Matemática',
      turma: '3º Ano A',
      aluno: 'João Silva',
      scannedAt: DateTime.now(),
    );
  }

  /// Cria uma instância a partir do conteúdo do QR Code
  /// Formato esperado: "PROVA:id;DISCIPLINA:nome;TURMA:turma;ALUNO:nome"
  factory QrCodeData.fromQrString(String qrContent) {
    final Map<String, String> data = {};

    for (final part in qrContent.split(';')) {
      final keyValue = part.split(':');
      if (keyValue.length == 2) {
        data[keyValue[0].toUpperCase()] = keyValue[1];
      }
    }

    return QrCodeData(
      provaId: data['PROVA'] ?? 'N/A',
      disciplina: data['DISCIPLINA'] ?? 'N/A',
      turma: data['TURMA'],
      aluno: data['ALUNO'],
      scannedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provaId': provaId,
      'disciplina': disciplina,
      'turma': turma,
      'aluno': aluno,
      'scannedAt': scannedAt.toIso8601String(),
    };
  }
}

/// Modelo para armazenar a imagem do gabarito capturada
class GabaritoImage {
  final File imageFile;
  final DateTime capturedAt;
  final String? imagePath;

  const GabaritoImage({
    required this.imageFile,
    required this.capturedAt,
    this.imagePath,
  });

  factory GabaritoImage.fromFile(File file) {
    return GabaritoImage(
      imageFile: file,
      capturedAt: DateTime.now(),
      imagePath: file.path,
    );
  }
}

/// Modelo completo de dados do scan (QR Code + Gabarito)
class ScanData {
  final QrCodeData qrData;
  final GabaritoImage? gabaritoImage;
  final List<String> detectedAnswers;
  final ScanStatus status;

  const ScanData({
    required this.qrData,
    this.gabaritoImage,
    this.detectedAnswers = const [],
    this.status = ScanStatus.incomplete,
  });

  ScanData copyWith({
    QrCodeData? qrData,
    GabaritoImage? gabaritoImage,
    List<String>? detectedAnswers,
    ScanStatus? status,
  }) {
    return ScanData(
      qrData: qrData ?? this.qrData,
      gabaritoImage: gabaritoImage ?? this.gabaritoImage,
      detectedAnswers: detectedAnswers ?? this.detectedAnswers,
      status: status ?? this.status,
    );
  }

  bool get isComplete =>
    status == ScanStatus.complete &&
    gabaritoImage != null &&
    detectedAnswers.isNotEmpty;
}

enum ScanStatus {
  incomplete,
  qrScanned,
  gabaritoCapturado,
  complete,
}
