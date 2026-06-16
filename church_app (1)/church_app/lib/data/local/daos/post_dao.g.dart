// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_dao.dart';

// ignore_for_file: type=lint
mixin _$PostDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $PostsTable get posts => attachedDatabase.posts;
  PostDaoManager get managers => PostDaoManager(this);
}

class PostDaoManager {
  final _$PostDaoMixin _db;
  PostDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$PostsTableTableManager get posts =>
      $$PostsTableTableManager(_db.attachedDatabase, _db.posts);
}
