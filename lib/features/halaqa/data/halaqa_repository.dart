import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

/// مستودع إدارة الحلقات والطالبات في قاعدة البيانات المحلية.
class HalaqaRepository {
  HalaqaRepository(this._db);

  final AppDatabase _db;

  Stream<List<HalaqatData>> watchAllHalaqat() {
    return (_db.select(_db.halaqat)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Future<List<HalaqatData>> getAllHalaqat() {
    return (_db.select(_db.halaqat)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  Future<int> createHalaqaWithStudents({
    required String name,
    String description = '',
    required List<String> studentNames,
  }) async {
    return _db.transaction(() async {
      final now = DateTime.now();
      final halaqaId = await _db.into(_db.halaqat).insert(
            HalaqatCompanion.insert(
              name: name.trim(),
              description: Value(description.trim()),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      for (final studentName in studentNames) {
        final trimmed = studentName.trim();
        if (trimmed.isEmpty) continue;
        await _db.into(_db.students).insert(
              StudentsCompanion.insert(
                halaqaId: halaqaId,
                name: trimmed,
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      }

      return halaqaId;
    });
  }

  Future<void> updateHalaqa({
    required int id,
    required String name,
    String description = '',
  }) async {
    await (_db.update(_db.halaqat)..where((t) => t.id.equals(id))).write(
      HalaqatCompanion(
        name: Value(name.trim()),
        description: Value(description.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteHalaqa(int id) async {
    await (_db.delete(_db.halaqat)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<Student>> watchActiveStudents(int halaqaId) {
    return (_db.select(_db.students)
          ..where((t) => t.halaqaId.equals(halaqaId) & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Future<int> addStudent({
    required int halaqaId,
    required String name,
  }) {
    final now = DateTime.now();
    return _db.into(_db.students).insert(
          StudentsCompanion.insert(
            halaqaId: halaqaId,
            name: name.trim(),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  Future<void> updateStudentName({
    required int studentId,
    required String name,
  }) async {
    await (_db.update(_db.students)..where((t) => t.id.equals(studentId)))
        .write(
      StudentsCompanion(
        name: Value(name.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteStudent(int studentId) async {
    await (_db.delete(_db.students)..where((t) => t.id.equals(studentId))).go();
  }
}
