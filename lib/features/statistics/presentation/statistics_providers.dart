import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../data/statistics_repository.dart';

enum StatisticsPeriod {
  week('أسبوع'),
  month('شهر'),
  term('فصل'),
  custom('مدى مخصص');

  const StatisticsPeriod(this.label);
  final String label;
}

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  return StatisticsRepository(ref.watch(appDatabaseProvider));
});

final selectedPeriodProvider =
    StateProvider<StatisticsPeriod>((ref) => StatisticsPeriod.week);

final customDateRangeProvider = StateProvider<DateTimeRange>((ref) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return DateTimeRange(
    start: today.subtract(const Duration(days: 6)),
    end: today,
  );
});

final effectiveDateRangeProvider = Provider<DateTimeRange>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  switch (period) {
    case StatisticsPeriod.week:
      return DateTimeRange(
        start: today.subtract(const Duration(days: 6)),
        end: today,
      );
    case StatisticsPeriod.month:
      return DateTimeRange(
        start: DateTime(today.year, today.month, 1),
        end: today,
      );
    case StatisticsPeriod.term:
      return DateTimeRange(
        start: today.subtract(const Duration(days: 89)),
        end: today,
      );
    case StatisticsPeriod.custom:
      return ref.watch(customDateRangeProvider);
  }
});

final halaqaStatisticsProvider = FutureProvider.family<List<StudentStatistics>,
    ({int halaqaId, DateTimeRange range})>((ref, params) {
  return ref.watch(statisticsRepositoryProvider).getHalaqaStatistics(
        halaqaId: params.halaqaId,
        startDate: params.range.start,
        endDate: params.range.end,
      );
});
