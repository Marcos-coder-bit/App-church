// lib/data/local/database.dart
// IMPORTANTE: Após qualquer alteração neste arquivo, execute:
//   flutter pub run build_runner build --delete-conflicting-outputs
// Isso regenerará o arquivo database.g.dart com os mixins necessários.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/user_dao.dart';
import 'daos/event_dao.dart';
import 'daos/cell_dao.dart';
import 'daos/post_dao.dart';
import 'daos/notification_dao.dart';
import 'daos/worship_schedule_dao.dart';

part 'database.g.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TABELAS
// ─────────────────────────────────────────────────────────────────────────────

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 100)();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get passwordSalt => text()();
  TextColumn get role => text().withDefault(const Constant('member'))();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get phone => text().nullable()();
  IntColumn get age => integer().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get sessionToken => text().nullable()();
  TextColumn get sessionTokenHash => text().nullable()();
  DateTimeColumn get sessionExpiresAt => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get eventDate => dateTime()();
  TextColumn get eventTime => text()();
  TextColumn get location => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get createdBy => integer().references(Users, #id)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class Cells extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get address => text().nullable()();
  TextColumn get leaderName => text().nullable()();
  TextColumn get leaderPhone => text().nullable()();
  TextColumn get schedule => text().nullable()();
  IntColumn get createdBy => integer().references(Users, #id)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class Posts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get content => text()();
  TextColumn get postType =>
      text().withDefault(const Constant('general'))();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isPinned =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdBy => integer().references(Users, #id)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class AppNotifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get payload => text().nullable()();
  BoolColumn get isRead =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class WorshipSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dayIndex => integer()();
  TextColumn get time => text()();
  TextColumn get name => text()();
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();
  IntColumn get createdBy => integer().references(Users, #id)();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

// ─────────────────────────────────────────────────────────────────────────────
// DATABASE
// ─────────────────────────────────────────────────────────────────────────────

@DriftDatabase(
  tables: [
    Users,
    Events,
    Cells,
    Posts,
    AppNotifications,
    WorshipSchedules,
  ],
  daos: [
    UserDao,
    EventDao,
    CellDao,
    PostDao,
    NotificationDao,
    WorshipScheduleDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openDatabase());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Adiciona colunas age e address à tabela users
          await m.addColumn(users, users.age);
          await m.addColumn(users, users.address);
        }
      },
    );
  }

  static QueryExecutor _openDatabase() {
    return driftDatabase(name: 'church_app_db');
  }
}
