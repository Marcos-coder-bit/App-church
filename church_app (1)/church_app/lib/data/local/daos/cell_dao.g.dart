// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cell_dao.dart';

// ignore_for_file: type=lint
mixin _$CellDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $CellsTable get cells => attachedDatabase.cells;
  CellDaoManager get managers => CellDaoManager(this);
}

class CellDaoManager {
  final _$CellDaoMixin _db;
  CellDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$CellsTableTableManager get cells =>
      $$CellsTableTableManager(_db.attachedDatabase, _db.cells);
}
