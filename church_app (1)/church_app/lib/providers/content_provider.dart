// lib/providers/content_provider.dart
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart' show Value;
import '../data/local/database.dart';

// ─────────────────────────────────────────────────────────────────────────────
// EVENT PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class EventProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<Event> _events = [];
  bool _isLoading = false;
  String? _error;

  EventProvider(this._db) {
    _db.eventDao.watchAllEvents().listen((list) {
      _events = list;
      notifyListeners();
    });
  }

  List<Event> get events => _events;
  List<Event> get upcomingEvents => _events
      .where((e) => e.eventDate.isAfter(
          DateTime.now().subtract(const Duration(hours: 1))))
      .toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> addEvent({
    required String title,
    required String? description,
    required DateTime eventDate,
    required String eventTime,
    required String? location,
    required String? imageUrl,
    required int createdBy,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _db.eventDao.insertEvent(EventsCompanion(
        title: Value(title),
        description: Value(description),
        eventDate: Value(eventDate),
        eventTime: Value(eventTime),
        location: Value(location),
        imageUrl: Value(imageUrl),
        createdBy: Value(createdBy),
      ));
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editEvent({
    required int id,
    required String title,
    required String? description,
    required DateTime eventDate,
    required String eventTime,
    required String? location,
    required String? imageUrl,
  }) async {
    try {
      await _db.eventDao.updateEventById(
        id,
        EventsCompanion(
          title: Value(title),
          description: Value(description),
          eventDate: Value(eventDate),
          eventTime: Value(eventTime),
          location: Value(location),
          imageUrl: Value(imageUrl),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> deleteEvent(int id) async {
    try {
      await _db.eventDao.deleteEvent(id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CELL PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class CellProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<Cell> _cells = [];
  bool _isLoading = false;
  String? _error;

  CellProvider(this._db) {
    _db.cellDao.watchAllCells().listen((list) {
      _cells = list;
      notifyListeners();
    });
  }

  List<Cell> get cells => _cells;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> addCell({
    required String name,
    required String? description,
    required double latitude,
    required double longitude,
    required String? address,
    required String? leaderName,
    required String? leaderPhone,
    required String? schedule,
    required int createdBy,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _db.cellDao.insertCell(CellsCompanion(
        name: Value(name),
        description: Value(description),
        latitude: Value(latitude),
        longitude: Value(longitude),
        address: Value(address),
        leaderName: Value(leaderName),
        leaderPhone: Value(leaderPhone),
        schedule: Value(schedule),
        createdBy: Value(createdBy),
      ));
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editCell({
    required int id,
    required String name,
    required String? description,
    required double latitude,
    required double longitude,
    required String? address,
    required String? leaderName,
    required String? leaderPhone,
    required String? schedule,
  }) async {
    try {
      await _db.cellDao.updateCellById(
        id,
        CellsCompanion(
          name: Value(name),
          description: Value(description),
          latitude: Value(latitude),
          longitude: Value(longitude),
          address: Value(address),
          leaderName: Value(leaderName),
          leaderPhone: Value(leaderPhone),
          schedule: Value(schedule),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  Future<bool> deleteCell(int id) async {
    try {
      await _db.cellDao.deleteCell(id);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// POST PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class PostProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<Post> _posts = [];

  PostProvider(this._db) {
    _db.postDao.watchAllPosts().listen((list) {
      _posts = list;
      notifyListeners();
    });
  }

  List<Post> get posts => _posts;
  List<Post> get pinnedPosts => _posts.where((p) => p.isPinned).toList();
  List<Post> get regularPosts => _posts.where((p) => !p.isPinned).toList();

  Future<bool> addPost({
    required String title,
    required String content,
    required String postType,
    required bool isPinned,
    required int createdBy,
    String? imageUrl,
  }) async {
    try {
      await _db.postDao.insertPost(PostsCompanion(
        title: Value(title),
        content: Value(content),
        postType: Value(postType),
        isPinned: Value(isPinned),
        imageUrl: Value(imageUrl),
        createdBy: Value(createdBy),
      ));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> editPost({
    required int id,
    required String title,
    required String content,
    required String postType,
    required bool isPinned,
    String? imageUrl,
  }) async {
    try {
      await _db.postDao.updatePostById(
        id,
        PostsCompanion(
          title: Value(title),
          content: Value(content),
          postType: Value(postType),
          isPinned: Value(isPinned),
          imageUrl: Value(imageUrl),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> togglePin(int id, bool current) async {
    await _db.postDao.togglePin(id, !current);
  }

  Future<bool> deletePost(int id) async {
    try {
      await _db.postDao.deletePost(id);
      return true;
    } catch (e) {
      return false;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// NOTIFICATION PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class NotificationProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;

  NotificationProvider(this._db) {
    _db.notificationDao.watchAllNotifications().listen((list) {
      _notifications = list;
      notifyListeners();
    });
    _db.notificationDao.watchUnreadCount().listen((count) {
      _unreadCount = count;
      notifyListeners();
    });
  }

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;

  Future<void> markAsRead(int id) async {
    await _db.notificationDao.markAsRead(id);
  }

  Future<void> markAllAsRead() async {
    await _db.notificationDao.markAllAsRead();
  }

  Future<void> deleteNotification(int id) async {
    await _db.notificationDao.deleteNotification(id);
  }

  Future<void> clearAll() async {
    await _db.notificationDao.deleteAllNotifications();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WORSHIP SCHEDULE PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class WorshipScheduleProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<WorshipSchedule> _schedules = [];

  WorshipScheduleProvider(this._db) {
    _db.worshipScheduleDao.watchActiveSchedules().listen((list) {
      _schedules = list;
      notifyListeners();
    });
  }

  List<WorshipSchedule> get schedules => _schedules;

  Future<bool> addSchedule({
    required int dayIndex,
    required String time,
    required String name,
    required int createdBy,
  }) async {
    try {
      await _db.worshipScheduleDao.insertSchedule(WorshipSchedulesCompanion(
        dayIndex: Value(dayIndex),
        time: Value(time),
        name: Value(name),
        createdBy: Value(createdBy),
      ));
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSchedule(int id) async {
    try {
      await _db.worshipScheduleDao.deleteSchedule(id);
      return true;
    } catch (e) {
      return false;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MEMBER PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class MemberProvider extends ChangeNotifier {
  final AppDatabase _db;
  List<User> _members = [];

  MemberProvider(this._db) {
    _db.userDao.watchAllActiveUsers().listen((list) {
      _members = list;
      notifyListeners();
    });
  }

  List<User> get members => _members;

  Future<bool> updateMemberRole(int userId, String role) async {
    try {
      await _db.userDao.updateUserRole(userId: userId, role: role);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deactivateMember(int userId) async {
    try {
      await _db.userDao.deactivateUser(userId);
      return true;
    } catch (e) {
      return false;
    }
  }
}
