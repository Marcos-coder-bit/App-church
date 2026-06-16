// lib/services/session_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants.dart';

/// Gerencia a sessão persistente do usuário.
/// Todos os dados sensíveis ficam no flutter_secure_storage (AES encriptado).
class SessionService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // ── Chaves no storage ─────────────────────────────────────────────────────
  static const String _keyUserId = 'session_user_id';
  static const String _keyUserEmail = 'session_user_email';
  static const String _keyUserName = 'session_user_name';
  static const String _keyUserRole = 'session_user_role';
  static const String _keySessionToken = 'session_token';
  static const String _keySessionExpiresAt = 'session_expires_at';
  static const String _keyRememberMe = 'session_remember_me';

  // ── Salvar sessão ─────────────────────────────────────────────────────────

  Future<void> saveSession({
    required int userId,
    required String email,
    required String name,
    required String role,
    required String sessionToken,
    bool rememberMe = true,
  }) async {
    final expiresAt = DateTime.now()
        .add(const Duration(days: AppConstants.sessionDurationDays));

    await Future.wait([
      _storage.write(key: _keyUserId, value: userId.toString()),
      _storage.write(key: _keyUserEmail, value: email),
      _storage.write(key: _keyUserName, value: name),
      _storage.write(key: _keyUserRole, value: role),
      _storage.write(key: _keySessionToken, value: sessionToken),
      _storage.write(
          key: _keySessionExpiresAt,
          value: expiresAt.toIso8601String()),
      _storage.write(
          key: _keyRememberMe, value: rememberMe.toString()),
    ]);
  }

  // ── Ler sessão salva ──────────────────────────────────────────────────────

  Future<SavedSession?> getSavedSession() async {
    final userId = await _storage.read(key: _keyUserId);
    final email = await _storage.read(key: _keyUserEmail);
    final name = await _storage.read(key: _keyUserName);
    final role = await _storage.read(key: _keyUserRole);
    final token = await _storage.read(key: _keySessionToken);
    final expiresAtStr = await _storage.read(key: _keySessionExpiresAt);
    final rememberMeStr = await _storage.read(key: _keyRememberMe);

    if (userId == null ||
        email == null ||
        name == null ||
        role == null ||
        token == null ||
        expiresAtStr == null) {
      return null;
    }

    final expiresAt = DateTime.tryParse(expiresAtStr);
    if (expiresAt == null || DateTime.now().isAfter(expiresAt)) {
      await clearSession();
      return null;
    }

    return SavedSession(
      userId: int.parse(userId),
      email: email,
      name: name,
      role: role,
      sessionToken: token,
      expiresAt: expiresAt,
      rememberMe: rememberMeStr == 'true',
    );
  }

  // ── Verificar se a sessão é válida ────────────────────────────────────────

  Future<bool> isSessionValid() async {
    final session = await getSavedSession();
    return session != null;
  }

  // ── Limpar sessão (logout) ────────────────────────────────────────────────

  Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _keyUserId),
      _storage.delete(key: _keyUserEmail),
      _storage.delete(key: _keyUserName),
      _storage.delete(key: _keyUserRole),
      _storage.delete(key: _keySessionToken),
      _storage.delete(key: _keySessionExpiresAt),
      _storage.delete(key: _keyRememberMe),
    ]);
  }

  // ── Atualizar token de sessão ─────────────────────────────────────────────

  Future<void> refreshSessionToken(String newToken) async {
    final expiresAt = DateTime.now()
        .add(const Duration(days: AppConstants.sessionDurationDays));
    await Future.wait([
      _storage.write(key: _keySessionToken, value: newToken),
      _storage.write(
          key: _keySessionExpiresAt,
          value: expiresAt.toIso8601String()),
    ]);
  }
}

class SavedSession {
  final int userId;
  final String email;
  final String name;
  final String role;
  final String sessionToken;
  final DateTime expiresAt;
  final bool rememberMe;

  const SavedSession({
    required this.userId,
    required this.email,
    required this.name,
    required this.role,
    required this.sessionToken,
    required this.expiresAt,
    required this.rememberMe,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
