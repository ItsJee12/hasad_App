import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../halaqa/presentation/halaqa_providers.dart';
import 'statistics_providers.dart';

/// شاشة 4: التقويم والإحصائيات (أسبوع/شهر/فصل/مدى مخصص).
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedHalaqa = ref.watch(selectedHalaqaProvider);
    final selectedPeriod = ref.watch(selectedPeriodProvider);
    final dateRange = ref.watch(effectiveDateRangeProvider);
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

    if (selectedHalaqa == null) {
      return const Scaffold(
        body: Center(child: Text('يرجى اختيار حلقة أولاً')),
      );
    }

    final statsAsync = ref.watch(
      halaqaStatisticsProvider(
        (halaqaId: selectedHalaqa.id, range: dateRange),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقويم والإحصائيات'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: StatisticsPeriod.values.map((period) {
                    final isSelected = period == selectedPeriod;
                    return ChoiceChip(
                      label: Text(period.label),
                      selected: isSelected,
                      selectedColor:
                          AppColors.emeraldGreen.withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.emeraldGreen
                            : AppColors.forestGreen,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                      ),
                      onSelected: (_) async {
                        ref.read(selectedPeriodProvider.notifier).state =
                            period;
                        if (period == StatisticsPeriod.custom) {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            initialDateRange: dateRange,
                          );
                          if (picked != null) {
                            ref.read(customDateRangeProvider.notifier).state =
                                picked;
                          }
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${DateFormatter.toShortArabic(dateRange.start)} - ${DateFormatter.toShortArabic(dateRange.end)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.forestGreen.withValues(alpha: 0.7),
                      ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: statsAsync.when(
                  data: (stats) {
                    if (stats.isEmpty) {
                      return const Center(
                        child: Text('لا توجد طالبات في هذه الحلقة'),
                      );
                    }

                    final totalPages = stats.fold<double>(
                      0,
                      (sum, item) => sum + item.totalPages,
                    );
                    final totalAbsences = stats.fold<int>(
                      0,
                      (sum, item) => sum + item.absenceDays,
                    );

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryMetricCard(
                                title: 'مجموع الصفحات',
                                value: DateFormatter.formatPages(totalPages),
                                icon: Icons.menu_book_outlined,
                                color: AppColors.emeraldGreen,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _SummaryMetricCard(
                                title: 'أيام الغياب',
                                value: totalAbsences.toString(),
                                icon: Icons.event_busy_outlined,
                                color: AppColors.absentRed,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...stats.map((item) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: const CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.warmCream,
                                backgroundImage: AssetImage(
                                  'assets/images/student_avatar.jpg',
                                ),
                              ),
                              title: Text(
                                item.student.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _StatBadge(
                                    label:
                                        '${DateFormatter.formatPages(item.totalPages)} صفحة',
                                    color: AppColors.emeraldGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  _StatBadge(
                                    label: '${item.absenceDays} غياب',
                                    color: item.absenceDays > 0
                                        ? AppColors.absentRed
                                        : AppColors.forestGreen
                                            .withValues(alpha: 0.6),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('حدث خطأ: $err')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.forestGreen.withValues(alpha: 0.75),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
