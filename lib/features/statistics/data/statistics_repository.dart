import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_formatter.dart';

class StudentStatistics {
  const StudentStatistics({
    required this.student,
    required this.totalPages,
    required this.absenceDays,
  });

  final Student student;
  final double totalPages;
  final int absenceDays;
}

/// مستودع حساب إحصائيات الحفظ والغياب لفترة زمنية محددة.
class StatisticsRepository {
  StatisticsRepository(this._db);

  final AppDatabase _db;

  Future<List<StudentStatistics>> getHalaqaStatistics({
    required int halaqaId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final startStr = DateFormatter.toStorageDate(startDate);
    final endStr = DateFormatter.toStorageDate(endDate);

    final students = await (_db.select(_db.students)
          ..where((t) => t.halaqaId.equals(halaqaId) & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    final records = await (_db.select(_db.attendanceRecords)
          ..where(
            (t) =>
                t.halaqaId.equals(halaqaId) &
                t.date.isBiggerOrEqualValue(startStr) &
                t.date.isSmallerOrEqualValue(endStr),
          ))
        .get();

    final pagesByStudent = <int, double>{};
    final absencesByStudent = <int, int>{};

    for (final record in records) {
      if (record.isPresent) {
        pagesByStudent[record.studentId] =
            (pagesByStudent[record.studentId] ?? 0.0) + record.pagesMemorized;
      } else {
        absencesByStudent[record.studentId] =
            (absencesByStudent[record.studentId] ?? 0) + 1;
      }
    }

    return students
        .map(
          (student) => StudentStatistics(
            student: student,
            totalPages: pagesByStudent[student.id] ?? 0.0,
            absenceDays: absencesByStudent[student.id] ?? 0,
          ),
        )
        .toList();
  }
}
