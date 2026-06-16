// lib/data/local/daos/user_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  // ── Consultas ─────────────────────────────────────────────────────────────

  Future<List<User>> getAllUsers() =>
      (select(users)..orderBy([(u) => OrderingTerm.asc(u.name)])).get();

  Future<List<User>> getActiveUsers() => (select(users)
        ..where((u) => u.isActive.equals(true))
        ..orderBy([(u) => OrderingTerm.asc(u.name)]))
      .get();

  Future<User?> getUserById(int id) =>
      (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<User?> getUserByEmail(String email) =>
      (select(users)..where((u) => u.email.equals(email))).getSingleOrNull();

  Stream<List<User>> watchAllActiveUsers() => (select(users)
        ..where((u) => u.isActive.equals(true))
        ..orderBy([(u) => OrderingTerm.asc(u.name)]))
      .watch();

  Future<List<User>> getUsersByRole(String role) => (select(users)
        ..where((u) => u.role.equals(role) & u.isActive.equals(true)))
      .get();

  // ── Inserção ──────────────────────────────────────────────────────────────

  Future<int> insertUser(UsersCompanion user) =>
      into(users).insert(user);

  // ── Atualização ───────────────────────────────────────────────────────────

  Future<bool> updateUser(User user) => update(users).replace(user);

  Future<int> updateUserSession({
    required int userId,
    required String? sessionToken,
    required String? sessionTokenHash,
    required DateTime? sessionExpiresAt,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          sessionToken: Value(sessionToken),
          sessionTokenHash: Value(sessionTokenHash),
          sessionExpiresAt: Value(sessionExpiresAt),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> updateUserPassword({
    required int userId,
    required String passwordHash,
    required String passwordSalt,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          passwordHash: Value(passwordHash),
          passwordSalt: Value(passwordSalt),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> updateUserPhoto({
    required int userId,
    required String? photoUrl,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          photoUrl: Value(photoUrl),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> updateUserEmail({
    required int userId,
    required String email,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          email: Value(email),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> updateUserRole({
    required int userId,
    required String role,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          role: Value(role),
          updatedAt: Value(DateTime.now()),
        ),
      );

  // ── Atualização de detalhes do membro (líder e admin) ────────────────────

  Future<int> updateMemberDetails({
    required int userId,
    required String name,
    String? phone,
    int? age,
    String? address,
  }) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          name: Value(name),
          phone: Value(phone),
          age: Value(age),
          address: Value(address),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> deactivateUser(int userId) =>
      (update(users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          isActive: const Value(false),
          sessionToken: const Value(null),
          sessionTokenHash: const Value(null),
          sessionExpiresAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );

  // ── Exclusão ──────────────────────────────────────────────────────────────

  Future<int> deleteUser(int userId) =>
      (delete(users)..where((u) => u.id.equals(userId))).go();
}
