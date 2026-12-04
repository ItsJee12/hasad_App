import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/date_formatter.dart';
import '../../statistics/data/statistics_repository.dart';
import 'gemini_ai_service.dart';

/// مستودع إدارة الملخص الذكي: تجميع البيانات المحلية، استدعاء Gemini، وحفظ آخر ملخص في Drift.
class SmartSummaryRepository {
  SmartSummaryRepository({
    required AppDatabase db,
    required StatisticsRepository statisticsRepository,
    required GeminiAiService aiService,
  })  : _db = db,
        _statisticsRepository = statisticsRepository,
        _aiService = aiService;

  final AppDatabase _db;
  final StatisticsRepository _statisticsRepository;
  final GeminiAiService _aiService;

  Stream<AiSummary?> watchSavedSummary(int halaqaId) {
    return (_db.select(_db.aiSummaries)
          ..where((t) => t.halaqaId.equals(halaqaId)))
        .watchSingleOrNull();
  }

  Future<void> saveSummary({
    required int halaqaId,
    required String summaryText,
    required String alertsText,
  }) async {
    final now = DateTime.now();
    await _db.into(_db.aiSummaries).insert(
          AiSummariesCompanion.insert(
            halaqaId: halaqaId,
            summaryText: summaryText,
            alertsText: alertsText,
            updatedAt: Value(now),
          ),
          onConflict: DoUpdate(
            (old) => AiSummariesCompanion(
              summaryText: Value(summaryText),
              alertsText: Value(alertsText),
              updatedAt: Value(now),
            ),
            target: [_db.aiSummaries.halaqaId],
          ),
        );
  }

  Future<String> buildHalaqaContext({
    required int halaqaId,
    required String halaqaName,
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 6));

    final stats = await _statisticsRepository.getHalaqaStatistics(
      halaqaId: halaqaId,
      startDate: weekAgo,
      endDate: today,
    );

    final startStr = DateFormatter.toStorageDate(weekAgo);
    final endStr = DateFormatter.toStorageDate(today);

    final notes = await (_db.select(_db.sessionNotes)
          ..where(
            (t) =>
                t.halaqaId.equals(halaqaId) &
                t.date.isBiggerOrEqualValue(startStr) &
                t.date.isSmallerOrEqualValue(endStr),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();

    final buffer = StringBuffer()
      ..writeln('الحلقة: $halaqaName')
      ..writeln('الفترة: آخر 7 أيام ($startStr إلى $endStr)')
      ..writeln('إحصائيات الطالبات:');

    if (stats.isEmpty) {
      buffer.writeln('- لا توجد طالبات مسجلات حالياً.');
    } else {
      for (final item in stats) {
        buffer.writeln(
          '- ${item.student.name}: ${DateFormatter.formatPages(item.totalPages)} صفحة، ${item.absenceDays} أيام غياب',
        );
      }
    }

    if (notes.isNotEmpty) {
      buffer.writeln('ملاحظات الجلسات:');
      for (final n in notes) {
        if (n.note.trim().isNotEmpty) {
          buffer.writeln('- ${n.date}: ${n.note.trim()}');
        }
      }
    }

    return buffer.toString();
  }

  Future<AiSummaryResult> refreshSummary({
    required int halaqaId,
    required String halaqaName,
  }) async {
    final contextPrompt = await buildHalaqaContext(
      halaqaId: halaqaId,
      halaqaName: halaqaName,
    );
    final result = await _aiService.generateSummary(contextPrompt);
    await saveSummary(
      halaqaId: halaqaId,
      summaryText: result.summary,
      alertsText: result.alerts,
    );
    return result;
  }

  Future<String> askQuestion({
    required int halaqaId,
    required String halaqaName,
    required String question,
  }) async {
    final contextPrompt = await buildHalaqaContext(
      halaqaId: halaqaId,
      halaqaName: halaqaName,
    );
    return _aiService.askQuestion(contextPrompt, question);
  }
}
