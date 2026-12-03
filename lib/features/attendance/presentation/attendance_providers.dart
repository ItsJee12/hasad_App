import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/date_formatter.dart';
import '../data/attendance_repository.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(appDatabaseProvider));
});

/// التاريخ المحدد في شاشة التحضير اليومي.
final selectedAttendanceDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final attendanceRecordsForDateProvider = StreamProvider.family<
    List<AttendanceRecord>, ({int halaqaId, DateTime date})>((ref, params) {
  return ref.watch(attendanceRepositoryProvider).watchRecordsForDate(
        halaqaId: params.halaqaId,
        date: DateFormatter.toStorageDate(params.date),
      );
});

final sessionNoteProvider = StreamProvider.family<SessionNote?,
    ({int halaqaId, DateTime date})>((ref, params) {
  return ref.watch(attendanceRepositoryProvider).watchSessionNote(
        halaqaId: params.halaqaId,
        date: DateFormatter.toStorageDate(params.date),
      );
});
