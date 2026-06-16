// lib/data/local/daos/post_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'post_dao.g.dart';

@DriftAccessor(tables: [Posts])
class PostDao extends DatabaseAccessor<AppDatabase> with _$PostDaoMixin {
  PostDao(super.db);

  Future<List<Post>> getAllPosts() => (select(posts)
        ..orderBy([
          (p) => OrderingTerm.desc(p.isPinned),
          (p) => OrderingTerm.desc(p.createdAt),
        ]))
      .get();

  Stream<List<Post>> watchAllPosts() => (select(posts)
        ..orderBy([
          (p) => OrderingTerm.desc(p.isPinned),
          (p) => OrderingTerm.desc(p.createdAt),
        ]))
      .watch();

  Future<List<Post>> getPinnedPosts() =>
      (select(posts)..where((p) => p.isPinned.equals(true))
        ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
          .get();

  Future<Post?> getPostById(int id) =>
      (select(posts)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertPost(PostsCompanion post) => into(posts).insert(post);

  Future<bool> updatePost(Post post) => update(posts).replace(post);

  Future<int> updatePostById(int id, PostsCompanion data) =>
      (update(posts)..where((p) => p.id.equals(id))).write(data);

  Future<int> deletePost(int id) =>
      (delete(posts)..where((p) => p.id.equals(id))).go();

  Future<int> togglePin(int id, bool isPinned) =>
      (update(posts)..where((p) => p.id.equals(id))).write(
        PostsCompanion(
          isPinned: Value(isPinned),
          updatedAt: Value(DateTime.now()),
        ),
      );
}
