// lib/data/local/daos/worship_schedule_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'worship_schedule_dao.g.dart';

@DriftAccessor(tables: [WorshipSchedules])
class WorshipScheduleDao extends DatabaseAccessor<AppDatabase>
    with _$WorshipScheduleDaoMixin {
  WorshipScheduleDao(super.db);

  Future<List<WorshipSchedule>> getAllSchedules() =>
      (select(worshipSchedules)
            ..orderBy([
              (s) => OrderingTerm.asc(s.dayIndex),
              (s) => OrderingTerm.asc(s.time),
            ]))
          .get();

  Stream<List<WorshipSchedule>> watchActiveSchedules() =>
      (select(worshipSchedules)
            ..where((s) => s.isActive.equals(true))
            ..orderBy([
              (s) => OrderingTerm.asc(s.dayIndex),
              (s) => OrderingTerm.asc(s.time),
            ]))
          .watch();

  Future<int> insertSchedule(WorshipSchedulesCompanion schedule) =>
      into(worshipSchedules).insert(schedule);

  Future<bool> updateSchedule(WorshipSchedule schedule) =>
      update(worshipSchedules).replace(schedule);

  Future<int> deleteSchedule(int id) =>
      (delete(worshipSchedules)..where((s) => s.id.equals(id))).go();

  Future<int> toggleActive(int id, bool isActive) =>
      (update(worshipSchedules)..where((s) => s.id.equals(id)))
          .write(WorshipSchedulesCompanion(isActive: Value(isActive)));
}
