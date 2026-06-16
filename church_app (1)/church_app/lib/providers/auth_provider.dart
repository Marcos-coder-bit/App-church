// lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../core/enums.dart';
import '../data/local/database.dart';
import '../services/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final AppDatabase _db;

  AuthStatus _status = AuthStatus.initial;
  User? _currentUser;
  String? _errorMessage;

  AuthProvider({required AuthService authService, required AppDatabase db})
      : _authService = authService,
        _db = db;

  // ── Getters ───────────────────────────────────────────────────────────────

  AuthStatus get status => _status;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  UserRole get userRole =>
      _currentUser != null
          ? UserRole.fromString(_currentUser!.role)
          : UserRole.member;

  bool get canManageContent => userRole.canManageContent;
  bool get canManageMembers => userRole.canManageMembers;

  // ── Auto-login na inicialização do app ────────────────────────────────────

  Future<void> tryAutoLogin() async {
    _setStatus(AuthStatus.loading);
    final result = await _authService.tryAutoLogin();
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _setStatus(AuthStatus.authenticated);
    } else {
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // ── Login ─────────────────────────────────────────────────────────────────

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    _setStatus(AuthStatus.loading);
    final result = await _authService.login(
        email: email, password: password, rememberMe: rememberMe);
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _errorMessage = null;
      _setStatus(AuthStatus.authenticated);
      return true;
    } else {
      _errorMessage = result.errorMessage;
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  // ── Registro ──────────────────────────────────────────────────────────────

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    final result =
        await _authService.register(name: name, email: email, password: password);
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _errorMessage = null;
      _setStatus(AuthStatus.authenticated);
      return true;
    } else {
      _errorMessage = result.errorMessage;
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────

  Future<bool> loginWithGoogle() async {
    _setStatus(AuthStatus.loading);
    final result = await _authService.loginWithGoogle();
    if (result.success && result.user != null) {
      _currentUser = result.user;
      _errorMessage = null;
      _setStatus(AuthStatus.authenticated);
      return true;
    } else {
      _errorMessage = result.errorMessage;
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    if (_currentUser == null) return;
    await _authService.logout(_currentUser!.id);
    _currentUser = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  // ── Atualizar dados do usuário atual ─────────────────────────────────────

  Future<void> refreshCurrentUser() async {
    if (_currentUser == null) return;
    final updated = await _db.userDao.getUserById(_currentUser!.id);
    if (updated != null) {
      _currentUser = updated;
      notifyListeners();
    }
  }

  // ── Alterar senha ─────────────────────────────────────────────────────────

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) return 'Usuário não autenticado.';
    final result = await _authService.changePassword(
      userId: _currentUser!.id,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return result.success ? null : result.errorMessage;
  }

  // ── Alterar email ─────────────────────────────────────────────────────────

  Future<String?> changeEmail({
    required String newEmail,
    required String currentPassword,
  }) async {
    if (_currentUser == null) return 'Usuário não autenticado.';
    final result = await _authService.changeEmail(
      userId: _currentUser!.id,
      newEmail: newEmail,
      currentPassword: currentPassword,
    );
    if (result.success && result.user != null) {
      _currentUser = result.user;
      notifyListeners();
      return null;
    }
    return result.errorMessage;
  }

  // ── Alterar foto ──────────────────────────────────────────────────────────

  Future<void> updatePhoto(String? photoUrl) async {
    if (_currentUser == null) return;
    await _db.userDao.updateUserPhoto(
        userId: _currentUser!.id, photoUrl: photoUrl);
    await refreshCurrentUser();
  }

  // ── Helpers internos ──────────────────────────────────────────────────────

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
