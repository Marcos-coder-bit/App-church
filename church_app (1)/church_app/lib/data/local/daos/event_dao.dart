// lib/data/local/daos/event_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'event_dao.g.dart';

@DriftAccessor(tables: [Events])
class EventDao extends DatabaseAccessor<AppDatabase> with _$EventDaoMixin {
  EventDao(super.db);

  Future<List<Event>> getAllEvents() =>
      (select(events)..orderBy([(e) => OrderingTerm.asc(e.eventDate)])).get();

  Future<List<Event>> getUpcomingEvents() => (select(events)
        ..where((e) => e.eventDate.isBiggerOrEqualValue(DateTime.now()))
        ..orderBy([(e) => OrderingTerm.asc(e.eventDate)]))
      .get();

  Future<List<Event>> getPastEvents() => (select(events)
        ..where((e) => e.eventDate.isSmallerThanValue(DateTime.now()))
        ..orderBy([(e) => OrderingTerm.desc(e.eventDate)]))
      .get();

  Stream<List<Event>> watchAllEvents() =>
      (select(events)..orderBy([(e) => OrderingTerm.asc(e.eventDate)])).watch();

  Stream<List<Event>> watchUpcomingEvents() => (select(events)
        ..where((e) => e.eventDate.isBiggerOrEqualValue(
            DateTime.now().subtract(const Duration(hours: 1))))
        ..orderBy([(e) => OrderingTerm.asc(e.eventDate)]))
      .watch();

  Future<Event?> getEventById(int id) =>
      (select(events)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<int> insertEvent(EventsCompanion event) =>
      into(events).insert(event);

  Future<bool> updateEvent(Event event) => update(events).replace(event);

  Future<int> updateEventById(int id, EventsCompanion data) =>
      (update(events)..where((e) => e.id.equals(id))).write(data);

  Future<int> deleteEvent(int id) =>
      (delete(events)..where((e) => e.id.equals(id))).go();
}
