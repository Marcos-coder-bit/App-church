// lib/core/security.dart
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'constants.dart';

/// Utilitários de segurança: hashing de senha com PBKDF2, tokens de sessão
class SecurityUtils {
  SecurityUtils._();

  // ── Geração de salt aleatório ─────────────────────────────────────────────
  static String generateSalt([int length = AppConstants.saltLength]) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  // ── Geração de token de sessão ────────────────────────────────────────────
  static String generateSessionToken(
      [int length = AppConstants.sessionTokenLength]) {
    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  // ── PBKDF2 com HMAC-SHA256 ────────────────────────────────────────────────
  // Derivação de chave com múltiplas iterações para resistência a ataques de
  // força bruta. Resultado retornado em base64url para armazenamento seguro.
  static String hashPassword(String password, String salt) {
    final key = _pbkdf2(
      password: password,
      salt: salt,
      iterations: AppConstants.pbkdf2Iterations,
      keyLength: 32,
    );
    return base64Url.encode(key);
  }

  static bool verifyPassword(String password, String salt, String storedHash) {
    final computed = hashPassword(password, salt);
    return _constantTimeEquals(computed, storedHash);
  }

  // ── Implementação interna de PBKDF2 ──────────────────────────────────────
  static Uint8List _pbkdf2({
    required String password,
    required String salt,
    required int iterations,
    required int keyLength,
  }) {
    final passwordBytes = utf8.encode(password);
    final saltBytes = utf8.encode(salt);
    final hmac = Hmac(sha256, passwordBytes);
    final result = Uint8List(keyLength);

    int blockNum = 1;
    int offset = 0;

    while (offset < keyLength) {
      final block = _processBlock(hmac, saltBytes, iterations, blockNum++);
      final copyLen =
          block.length < keyLength - offset ? block.length : keyLength - offset;
      result.setRange(offset, offset + copyLen, block, 0);
      offset += copyLen;
    }

    return result;
  }

  static Uint8List _processBlock(
      Hmac hmac, List<int> salt, int iterations, int blockNum) {
    final input = Uint8List(salt.length + 4);
    input.setRange(0, salt.length, salt);
    input[salt.length] = (blockNum >> 24) & 0xFF;
    input[salt.length + 1] = (blockNum >> 16) & 0xFF;
    input[salt.length + 2] = (blockNum >> 8) & 0xFF;
    input[salt.length + 3] = blockNum & 0xFF;

    var u = Uint8List.fromList(hmac.convert(input).bytes);
    final result = Uint8List.fromList(u);

    for (int i = 1; i < iterations; i++) {
      u = Uint8List.fromList(hmac.convert(u).bytes);
      for (int j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }

    return result;
  }

  // ── Comparação de strings em tempo constante ──────────────────────────────
  // Evita timing attacks
  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  // ── Hash simples para tokens de sessão ───────────────────────────────────
  static String hashToken(String token) {
    final bytes = utf8.encode(token);
    return sha256.convert(bytes).toString();
  }

  // ── Validação de força de senha ───────────────────────────────────────────
  static PasswordStrength checkPasswordStrength(String password) {
    if (password.length < 6) return PasswordStrength.weak;
    bool hasUpper = password.contains(RegExp(r'[A-Z]'));
    bool hasLower = password.contains(RegExp(r'[a-z]'));
    bool hasDigit = password.contains(RegExp(r'[0-9]'));
    bool hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    int score =
        [hasUpper, hasLower, hasDigit, hasSpecial].where((b) => b).length;
    if (password.length >= 12 && score >= 3) return PasswordStrength.strong;
    if (password.length >= 8 && score >= 2) return PasswordStrength.medium;
    return PasswordStrength.weak;
  }

  // ── Sanitização básica de input ───────────────────────────────────────────
  static String sanitizeInput(String input) {
    return input.trim().replaceAll(RegExp(r"""[<>"';&]"""), '');
  }

  // ── Validação de email ────────────────────────────────────────────────────
  static bool isValidEmail(String email) {
    final regex = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    return regex.hasMatch(email.trim());
  }
}

enum PasswordStrength { weak, medium, strong }

extension PasswordStrengthExtension on PasswordStrength {
  String get label {
    switch (this) {
      case PasswordStrength.weak:
        return 'Fraca';
      case PasswordStrength.medium:
        return 'Média';
      case PasswordStrength.strong:
        return 'Forte';
    }
  }
}
