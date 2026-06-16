// lib/services/auth_service.dart
import 'package:drift/drift.dart' show Value;
import 'package:google_sign_in/google_sign_in.dart';
import '../core/security.dart';
import '../data/local/database.dart';
import 'session_service.dart';

class AuthResult {
  final bool success;
  final String? errorMessage;
  final User? user;

  const AuthResult({required this.success, this.errorMessage, this.user});

  factory AuthResult.success(User user) =>
      AuthResult(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult(success: false, errorMessage: message);
}

class AuthService {
  final AppDatabase _db;
  final SessionService _sessionService;
  final GoogleSignIn _googleSignIn;

  AuthService({
    required AppDatabase db,
    required SessionService sessionService,
    GoogleSignIn? googleSignIn,
  })  : _db = db,
        _sessionService = sessionService,
        _googleSignIn =
            googleSignIn ?? GoogleSignIn(scopes: ['email', 'profile']);

  // ── Registro com email/senha ───────────────────────────────────────────────

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String role = 'member',
  }) async {
    try {
      final sanitizedName = SecurityUtils.sanitizeInput(name.trim());
      final sanitizedEmail = email.trim().toLowerCase();

      if (!SecurityUtils.isValidEmail(sanitizedEmail)) {
        return AuthResult.failure('E-mail inválido.');
      }

      if (sanitizedName.length < 2) {
        return AuthResult.failure('Nome deve ter pelo menos 2 caracteres.');
      }

      final passwordStrength = SecurityUtils.checkPasswordStrength(password);
      if (passwordStrength == PasswordStrength.weak && password.length < 6) {
        return AuthResult.failure(
            'Senha muito fraca. Use pelo menos 6 caracteres.');
      }

      // Verifica se email já existe
      final existing = await _db.userDao.getUserByEmail(sanitizedEmail);
      if (existing != null) {
        return AuthResult.failure('E-mail já cadastrado.');
      }

      final salt = SecurityUtils.generateSalt();
      final passwordHash = SecurityUtils.hashPassword(password, salt);
      final sessionToken = SecurityUtils.generateSessionToken();

      final userId = await _db.userDao.insertUser(UsersCompanion(
        name: Value(sanitizedName),
        email: Value(sanitizedEmail),
        passwordHash: Value(passwordHash),
        passwordSalt: Value(salt),
        role: Value(role),
        sessionToken: Value(sessionToken),
        sessionTokenHash: Value(SecurityUtils.hashToken(sessionToken)),
        sessionExpiresAt: Value(DateTime.now().add(const Duration(days: 30))),
      ));

      final user = await _db.userDao.getUserById(userId);
      if (user == null) {
        return AuthResult.failure('Erro ao criar conta.');
      }

      await _sessionService.saveSession(
        userId: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
        sessionToken: sessionToken,
      );

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Erro inesperado: ${e.toString()}');
    }
  }

  // ── Login com email/senha ─────────────────────────────────────────────────

  Future<AuthResult> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    try {
      final sanitizedEmail = email.trim().toLowerCase();

      final user = await _db.userDao.getUserByEmail(sanitizedEmail);
      if (user == null) {
        return AuthResult.failure('E-mail ou senha incorretos.');
      }

      if (!user.isActive) {
        return AuthResult.failure(
            'Conta desativada. Entre em contato com o administrador.');
      }

      final isPasswordValid = SecurityUtils.verifyPassword(
          password, user.passwordSalt, user.passwordHash);
      if (!isPasswordValid) {
        return AuthResult.failure('E-mail ou senha incorretos.');
      }

      final sessionToken = SecurityUtils.generateSessionToken();
      await _db.userDao.updateUserSession(
        userId: user.id,
        sessionToken: sessionToken,
        sessionTokenHash: SecurityUtils.hashToken(sessionToken),
        sessionExpiresAt: DateTime.now().add(const Duration(days: 30)),
      );

      if (rememberMe) {
        await _sessionService.saveSession(
          userId: user.id,
          email: user.email,
          name: user.name,
          role: user.role,
          sessionToken: sessionToken,
          rememberMe: rememberMe,
        );
      }

      // Retorna usuário atualizado
      final updatedUser = await _db.userDao.getUserById(user.id);
      return AuthResult.success(updatedUser!);
    } catch (e) {
      return AuthResult.failure('Erro ao fazer login: ${e.toString()}');
    }
  }

  // ── Login com Google ──────────────────────────────────────────────────────

  Future<AuthResult> loginWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return AuthResult.failure('Login com Google cancelado.');
      }

      final email = googleUser.email.toLowerCase();
      final name = googleUser.displayName ?? email.split('@').first;
      final photoUrl = googleUser.photoUrl;

      // Verifica se já existe conta com esse email
      User? user = await _db.userDao.getUserByEmail(email);

      if (user == null) {
        // Cria conta automaticamente para usuários do Google
        final salt = SecurityUtils.generateSalt();
        // Senha temporária aleatória (usuário não usa senha, só Google)
        final tempPass = SecurityUtils.generateSessionToken(32);
        final passHash = SecurityUtils.hashPassword(tempPass, salt);
        final sessionToken = SecurityUtils.generateSessionToken();

        final userId = await _db.userDao.insertUser(UsersCompanion(
          name: Value(name),
          email: Value(email),
          passwordHash: Value(passHash),
          passwordSalt: Value(salt),
          role: const Value('member'),
          photoUrl: Value(photoUrl),
          sessionToken: Value(sessionToken),
          sessionTokenHash: Value(SecurityUtils.hashToken(sessionToken)),
          sessionExpiresAt: Value(DateTime.now().add(const Duration(days: 30))),
        ));

        user = await _db.userDao.getUserById(userId);
      } else {
        // Atualiza foto e sessão
        final sessionToken = SecurityUtils.generateSessionToken();
        await _db.userDao.updateUserSession(
          userId: user.id,
          sessionToken: sessionToken,
          sessionTokenHash: SecurityUtils.hashToken(sessionToken),
          sessionExpiresAt: DateTime.now().add(const Duration(days: 30)),
        );
        if (photoUrl != null) {
          await _db.userDao
              .updateUserPhoto(userId: user.id, photoUrl: photoUrl);
        }
        user = await _db.userDao.getUserById(user.id);
      }

      if (user == null) return AuthResult.failure('Erro ao processar login.');

      await _sessionService.saveSession(
        userId: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
        sessionToken: user.sessionToken!,
      );

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Erro no Google Sign-In: ${e.toString()}');
    }
  }

  // ── Auto-login a partir de sessão salva ───────────────────────────────────

  Future<AuthResult> tryAutoLogin() async {
    try {
      final session = await _sessionService.getSavedSession();
      if (session == null) return AuthResult.failure('Sem sessão salva.');

      final user = await _db.userDao.getUserById(session.userId);
      if (user == null) {
        await _sessionService.clearSession();
        return AuthResult.failure('Usuário não encontrado.');
      }

      if (!user.isActive) {
        await _sessionService.clearSession();
        return AuthResult.failure('Conta desativada.');
      }

      // Verifica se o token no banco ainda é válido
      if (user.sessionToken == null ||
          user.sessionExpiresAt == null ||
          DateTime.now().isAfter(user.sessionExpiresAt!)) {
        await _sessionService.clearSession();
        return AuthResult.failure('Sessão expirada.');
      }

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Erro no auto-login.');
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout(int userId) async {
    await Future.wait([
      _db.userDao.updateUserSession(
        userId: userId,
        sessionToken: null,
        sessionTokenHash: null,
        sessionExpiresAt: null,
      ),
      _sessionService.clearSession(),
      _googleSignIn.signOut(),
    ]);
  }

  // ── Alterar senha ─────────────────────────────────────────────────────────

  Future<AuthResult> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = await _db.userDao.getUserById(userId);
      if (user == null) return AuthResult.failure('Usuário não encontrado.');

      final isValid = SecurityUtils.verifyPassword(
          currentPassword, user.passwordSalt, user.passwordHash);
      if (!isValid) {
        return AuthResult.failure('Senha atual incorreta.');
      }

      if (SecurityUtils.checkPasswordStrength(newPassword) ==
              PasswordStrength.weak &&
          newPassword.length < 6) {
        return AuthResult.failure(
            'Nova senha muito fraca. Use pelo menos 6 caracteres.');
      }

      final newSalt = SecurityUtils.generateSalt();
      final newHash = SecurityUtils.hashPassword(newPassword, newSalt);

      await _db.userDao.updateUserPassword(
        userId: userId,
        passwordHash: newHash,
        passwordSalt: newSalt,
      );

      return AuthResult.success(user);
    } catch (e) {
      return AuthResult.failure('Erro ao alterar senha.');
    }
  }

  // ── Alterar email ─────────────────────────────────────────────────────────

  Future<AuthResult> changeEmail({
    required int userId,
    required String newEmail,
    required String currentPassword,
  }) async {
    try {
      final sanitizedEmail = newEmail.trim().toLowerCase();
      if (!SecurityUtils.isValidEmail(sanitizedEmail)) {
        return AuthResult.failure('E-mail inválido.');
      }

      final user = await _db.userDao.getUserById(userId);
      if (user == null) return AuthResult.failure('Usuário não encontrado.');

      final isValid = SecurityUtils.verifyPassword(
          currentPassword, user.passwordSalt, user.passwordHash);
      if (!isValid) {
        return AuthResult.failure('Senha incorreta.');
      }

      final existing = await _db.userDao.getUserByEmail(sanitizedEmail);
      if (existing != null && existing.id != userId) {
        return AuthResult.failure('E-mail já em uso.');
      }

      await _db.userDao.updateUserEmail(userId: userId, email: sanitizedEmail);
      await _sessionService.saveSession(
        userId: user.id,
        email: sanitizedEmail,
        name: user.name,
        role: user.role,
        sessionToken: user.sessionToken ?? '',
      );

      final updated = await _db.userDao.getUserById(userId);
      return AuthResult.success(updated!);
    } catch (e) {
      return AuthResult.failure('Erro ao alterar e-mail.');
    }
  }
}
