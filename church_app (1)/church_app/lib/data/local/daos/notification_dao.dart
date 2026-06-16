// lib/data/local/daos/notification_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'notification_dao.g.dart';

@DriftAccessor(tables: [AppNotifications])
class NotificationDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationDaoMixin {
  NotificationDao(super.db);

  Future<List<AppNotification>> getAllNotifications() =>
      (select(appNotifications)
            ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
          .get();

  Stream<List<AppNotification>> watchAllNotifications() =>
      (select(appNotifications)
            ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
          .watch();

  Future<int> getUnreadCount() async {
    final result = await (select(appNotifications)
          ..where((n) => n.isRead.equals(false)))
        .get();
    return result.length;
  }

  Stream<int> watchUnreadCount() {
    return (select(appNotifications)
          ..where((n) => n.isRead.equals(false)))
        .watch()
        .map((list) => list.length);
  }

  Future<int> insertNotification(AppNotificationsCompanion notification) =>
      into(appNotifications).insert(notification);

  Future<int> markAsRead(int id) =>
      (update(appNotifications)..where((n) => n.id.equals(id)))
          .write(const AppNotificationsCompanion(isRead: Value(true)));

  Future<int> markAllAsRead() =>
      (update(appNotifications)..where((n) => n.isRead.equals(false)))
          .write(const AppNotificationsCompanion(isRead: Value(true)));

  Future<int> deleteNotification(int id) =>
      (delete(appNotifications)..where((n) => n.id.equals(id))).go();

  Future<int> deleteAllNotifications() => delete(appNotifications).go();
}
