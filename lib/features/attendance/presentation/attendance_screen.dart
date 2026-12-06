import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/success_bottom_sheet.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../halaqa/presentation/halaqa_providers.dart';
import 'attendance_providers.dart';

/// شاشة 3: التحضير والحفظ اليومي مع الحفظ التلقائي الفوري.
class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedHalaqa = ref.watch(selectedHalaqaProvider);
    final selectedDate = ref.watch(selectedAttendanceDateProvider);

    if (selectedHalaqa == null) {
      return const Scaffold(
        body: Center(child: Text('يرجى اختيار حلقة أولاً')),
      );
    }

    final studentsAsync = ref.watch(activeStudentsProvider(selectedHalaqa.id));
    final recordsAsync = ref.watch(
      attendanceRecordsForDateProvider(
        (halaqaId: selectedHalaqa.id, date: selectedDate),
      ),
    );
    final noteAsync = ref.watch(
      sessionNoteProvider((halaqaId: selectedHalaqa.id, date: selectedDate)),
    );

    final hasNote = (noteAsync.valueOrNull?.note ?? '').trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedHalaqa.name),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final students = studentsAsync.valueOrNull ?? [];
              if (students.isEmpty) return;

              final dateStr = DateFormatter.toStorageDate(selectedDate);
              final recordsMap = <int, AttendanceRecord>{
                for (final r in recordsAsync.valueOrNull ?? []) r.studentId: r,
              };
              final repo = ref.read(attendanceRepositoryProvider);

              for (final student in students) {
                final existing = recordsMap[student.id];
                final pages = (existing != null && existing.pagesMemorized > 0)
                    ? existing.pagesMemorized
                    : 1.0;
                await repo.upsertRecord(
                  halaqaId: selectedHalaqa.id,
                  studentId: student.id,
                  date: dateStr,
                  isPresent: true,
                  pagesMemorized: pages,
                );
              }

              if (context.mounted) {
                await SuccessBottomSheet.show(
                  context,
                  message: 'تم تسجيل حضور اليوم بنجاح',
                );
              }
            },
            icon: const Icon(
              Icons.done_all_rounded,
              size: 18,
              color: AppColors.emeraldGreen,
            ),
            label: const Text(
              'الكل حاضر',
              style: TextStyle(
                fontFamily: 'Thmanyah',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.emeraldGreen,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _showSessionNoteDialog(
              context,
              ref,
              halaqaId: selectedHalaqa.id,
              date: selectedDate,
              initialNote: noteAsync.valueOrNull?.note ?? '',
            ),
            icon: Icon(
              hasNote ? Icons.note_alt : Icons.note_alt_outlined,
              color: hasNote ? AppColors.harvestGold : AppColors.forestGreen,
            ),
            tooltip: 'ملاحظة الجلسة',
          ),
        ],
      ),
      body: Column(
        children: [
          _DateHeader(
            selectedDate: selectedDate,
            onDateChanged: (newDate) {
              ref.read(selectedAttendanceDateProvider.notifier).state = newDate;
            },
          ),
          Expanded(
            child: studentsAsync.when(
              data: (students) {
                if (students.isEmpty) {
                  return const Center(
                    child: Text('لا توجد طالبات مسجلات في هذه الحلقة'),
                  );
                }

                final recordsMap = <int, AttendanceRecord>{
                  for (final r in recordsAsync.valueOrNull ?? [])
                    r.studentId: r,
                };

                final columns = ResponsiveHelper.gridColumnCount(context);
                final dateStr = DateFormatter.toStorageDate(selectedDate);

                if (columns == 1) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final record = recordsMap[student.id];
                      return _StudentAttendanceCard(
                        student: student,
                        isPresent: record?.isPresent ?? true,
                        pagesMemorized: record?.pagesMemorized ?? 1.0,
                        onTogglePresence: (newPresent) {
                          ref.read(attendanceRepositoryProvider).upsertRecord(
                                halaqaId: selectedHalaqa.id,
                                studentId: student.id,
                                date: dateStr,
                                isPresent: newPresent,
                                pagesMemorized: newPresent ? 1.0 : 0.0,
                              );
                        },
                        onPagesChanged: (newPages) {
                          ref.read(attendanceRepositoryProvider).upsertRecord(
                                halaqaId: selectedHalaqa.id,
                                studentId: student.id,
                                date: dateStr,
                                isPresent: true,
                                pagesMemorized: newPages,
                              );
                        },
                      );
                    },
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 124,
                  ),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    final record = recordsMap[student.id];
                    return _StudentAttendanceCard(
                      student: student,
                      isPresent: record?.isPresent ?? true,
                      pagesMemorized: record?.pagesMemorized ?? 1.0,
                      onTogglePresence: (newPresent) {
                        ref.read(attendanceRepositoryProvider).upsertRecord(
                              halaqaId: selectedHalaqa.id,
                              studentId: student.id,
                              date: dateStr,
                              isPresent: newPresent,
                              pagesMemorized: newPresent ? 1.0 : 0.0,
                            );
                      },
                      onPagesChanged: (newPages) {
                        ref.read(attendanceRepositoryProvider).upsertRecord(
                              halaqaId: selectedHalaqa.id,
                              studentId: student.id,
                              date: dateStr,
                              isPresent: true,
                              pagesMemorized: newPages,
                            );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('حدث خطأ: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSessionNoteDialog(
    BuildContext context,
    WidgetRef ref, {
    required int halaqaId,
    required DateTime date,
    required String initialNote,
  }) async {
    final controller = TextEditingController(text: initialNote);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ملاحظة الجلسة'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'اكتبي ملاحظاتك حول جلسة اليوم...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(attendanceRepositoryProvider).upsertSessionNote(
                    halaqaId: halaqaId,
                    date: DateFormatter.toStorageDate(date),
                    note: controller.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({
    required this.selectedDate,
    required this.onDateChanged,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: AppColors.forestGreen.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => onDateChanged(
              selectedDate.subtract(const Duration(days: 1)),
            ),
            icon: const Icon(Icons.chevron_right),
            tooltip: 'اليوم السابق',
          ),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null) {
                onDateChanged(picked);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.emeraldGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormatter.toArabicDisplay(selectedDate),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => onDateChanged(
              selectedDate.add(const Duration(days: 1)),
            ),
            icon: const Icon(Icons.chevron_left),
            tooltip: 'اليوم التالي',
          ),
        ],
      ),
    );
  }
}

class _StudentAttendanceCard extends StatelessWidget {
  const _StudentAttendanceCard({
    required this.student,
    required this.isPresent,
    required this.pagesMemorized,
    required this.onTogglePresence,
    required this.onPagesChanged,
  });

  final Student student;
  final bool isPresent;
  final double pagesMemorized;
  final ValueChanged<bool> onTogglePresence;
  final ValueChanged<double> onPagesChanged;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        isPresent ? AppColors.emeraldGreen : AppColors.absentRed;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.warmCream,
              backgroundImage: AssetImage('assets/images/student_avatar.jpg'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    student.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => onTogglePresence(!isPresent),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        isPresent ? 'حاضرة' : 'غائبة',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Opacity(
              opacity: isPresent ? 1.0 : 0.4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton.outlined(
                    onPressed: isPresent && pagesMemorized > 0
                        ? () => onPagesChanged(
                              (pagesMemorized - 0.5).clamp(0.0, 20.0),
                            )
                        : null,
                    icon: const Icon(Icons.remove, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'إنقاص نصف صفحة',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormatter.formatPages(
                            isPresent ? pagesMemorized : 0.0,
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'صفحة',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.forestGreen
                                        .withValues(alpha: 0.65),
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.outlined(
                    onPressed: isPresent
                        ? () => onPagesChanged(
                              (pagesMemorized + 0.5).clamp(0.0, 20.0),
                            )
                        : null,
                    icon: const Icon(Icons.add, size: 18),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'زيادة نصف صفحة',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
