import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

/// مستودع التحضير اليومي، صفحات الحفظ، وملاحظات الجلسة.
class AttendanceRepository {
  AttendanceRepository(this._db);

  final AppDatabase _db;

  Stream<List<AttendanceRecord>> watchRecordsForDate({
    required int halaqaId,
    required String date,
  }) {
    return (_db.select(_db.attendanceRecords)
          ..where((t) => t.halaqaId.equals(halaqaId) & t.date.equals(date)))
        .watch();
  }

  /// حفظ تلقائي فوري لسجل الطالبة (إدراج أو تحديث).
  Future<void> upsertRecord({
    required int halaqaId,
    required int studentId,
    required String date,
    required bool isPresent,
    required double pagesMemorized,
  }) async {
    final now = DateTime.now();
    await _db.into(_db.attendanceRecords).insert(
          AttendanceRecordsCompanion.insert(
            halaqaId: halaqaId,
            studentId: studentId,
            date: date,
            isPresent: Value(isPresent),
            pagesMemorized: Value(pagesMemorized),
            updatedAt: Value(now),
          ),
          onConflict: DoUpdate(
            (old) => AttendanceRecordsCompanion(
              isPresent: Value(isPresent),
              pagesMemorized: Value(pagesMemorized),
              updatedAt: Value(now),
            ),
            target: [
              _db.attendanceRecords.halaqaId,
              _db.attendanceRecords.studentId,
              _db.attendanceRecords.date,
            ],
          ),
        );
  }

  Stream<SessionNote?> watchSessionNote({
    required int halaqaId,
    required String date,
  }) {
    return (_db.select(_db.sessionNotes)
          ..where((t) => t.halaqaId.equals(halaqaId) & t.date.equals(date)))
        .watchSingleOrNull();
  }

  Future<void> upsertSessionNote({
    required int halaqaId,
    required String date,
    required String note,
  }) async {
    final now = DateTime.now();
    await _db.into(_db.sessionNotes).insert(
          SessionNotesCompanion.insert(
            halaqaId: halaqaId,
            date: date,
            note: Value(note.trim()),
            updatedAt: Value(now),
          ),
          onConflict: DoUpdate(
            (old) => SessionNotesCompanion(
              note: Value(note.trim()),
              updatedAt: Value(now),
            ),
            target: [
              _db.sessionNotes.halaqaId,
              _db.sessionNotes.date,
            ],
          ),
        );
  }
}
