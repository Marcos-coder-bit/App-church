// lib/data/local/daos/cell_dao.dart
import 'package:drift/drift.dart';
import '../database.dart';

part 'cell_dao.g.dart';

@DriftAccessor(tables: [Cells])
class CellDao extends DatabaseAccessor<AppDatabase> with _$CellDaoMixin {
  CellDao(super.db);

  Future<List<Cell>> getAllCells() =>
      (select(cells)..orderBy([(c) => OrderingTerm.asc(c.name)])).get();

  Stream<List<Cell>> watchAllCells() =>
      (select(cells)..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();

  Future<Cell?> getCellById(int id) =>
      (select(cells)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<int> insertCell(CellsCompanion cell) => into(cells).insert(cell);

  Future<bool> updateCell(Cell cell) => update(cells).replace(cell);

  Future<int> updateCellById(int id, CellsCompanion data) =>
      (update(cells)..where((c) => c.id.equals(id))).write(data);

  Future<int> deleteCell(int id) =>
      (delete(cells)..where((c) => c.id.equals(id))).go();
}
