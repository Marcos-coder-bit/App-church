// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worship_schedule_dao.dart';

// ignore_for_file: type=lint
mixin _$WorshipScheduleDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $WorshipSchedulesTable get worshipSchedules =>
      attachedDatabase.worshipSchedules;
  WorshipScheduleDaoManager get managers => WorshipScheduleDaoManager(this);
}

class WorshipScheduleDaoManager {
  final _$WorshipScheduleDaoMixin _db;
  WorshipScheduleDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$WorshipSchedulesTableTableManager get worshipSchedules =>
      $$WorshipSchedulesTableTableManager(
          _db.attachedDatabase, _db.worshipSchedules);
}
