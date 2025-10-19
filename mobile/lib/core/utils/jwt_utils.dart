import 'package:jwt_decode/jwt_decode.dart';

/// Utilitários para trabalhar com JWT (JSON Web Tokens)
class JwtUtils {
  /// Verifica se um token JWT está expirado
  /// Retorna true se o token está expirado ou inválido
  static bool isTokenExpired(String? token) {
    if (token == null || token.isEmpty) {
      return true;
    }

    try {
      // Decodifica o token
      final isExpired = Jwt.isExpired(token);
      return isExpired;
    } catch (e) {
      // Se houver erro ao decodificar, considera como expirado
      return true;
    }
  }

  /// Obtém a data de expiração do token
  /// Retorna null se o token for inválido
  static DateTime? getExpirationDate(String? token) {
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final expirationDate = Jwt.getExpiryDate(token);
      return expirationDate;
    } catch (e) {
      return null;
    }
  }

  /// Verifica se o token está próximo de expirar
  /// Considera "próximo" como faltando menos de 5 minutos
  static bool isTokenExpiringSoon(String? token,
      {Duration threshold = const Duration(minutes: 5)}) {
    if (token == null || token.isEmpty) {
      return true;
    }

    try {
      final expirationDate = getExpirationDate(token);
      if (expirationDate == null) {
        return true;
      }

      final now = DateTime.now();
      final timeUntilExpiry = expirationDate.difference(now);

      // Se falta menos que o threshold, está próximo de expirar
      return timeUntilExpiry <= threshold;
    } catch (e) {
      return true;
    }
  }

  /// Extrai o payload do token sem validar a assinatura
  /// IMPORTANTE: Use apenas para leitura de dados não-críticos
  /// A validação real da assinatura é feita no backend
  static Map<String, dynamic>? getPayload(String? token) {
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final payload = Jwt.parseJwt(token);
      return payload;
    } catch (e) {
      return null;
    }
  }

  /// Obtém o email (subject) do token
  static String? getEmailFromToken(String? token) {
    final payload = getPayload(token);
    return payload?['sub'] as String?;
  }

  /// Obtém informações de tempo do token
  static TokenTimeInfo? getTokenTimeInfo(String? token) {
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final expirationDate = getExpirationDate(token);
      if (expirationDate == null) {
        return null;
      }

      final now = DateTime.now();
      final isExpired = now.isAfter(expirationDate);
      final timeUntilExpiry = expirationDate.difference(now);

      return TokenTimeInfo(
        expirationDate: expirationDate,
        isExpired: isExpired,
        timeUntilExpiry: isExpired ? Duration.zero : timeUntilExpiry,
      );
    } catch (e) {
      return null;
    }
  }
}

/// Informações de tempo de um token JWT
class TokenTimeInfo {
  final DateTime expirationDate;
  final bool isExpired;
  final Duration timeUntilExpiry;

  TokenTimeInfo({
    required this.expirationDate,
    required this.isExpired,
    required this.timeUntilExpiry,
  });

  /// Verifica se o token está próximo de expirar
  bool isExpiringSoon([Duration threshold = const Duration(minutes: 5)]) {
    return timeUntilExpiry <= threshold && !isExpired;
  }

  @override
  String toString() {
    return 'TokenTimeInfo(expirationDate: $expirationDate, isExpired: $isExpired, timeUntilExpiry: $timeUntilExpiry)';
  }
}
