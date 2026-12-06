import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/success_bottom_sheet.dart';
import '../../../core/utils/responsive_helper.dart';
import 'halaqa_providers.dart';

/// شاشة 2: اختيار الحلقة، إنشاء حلقة جديدة، وإدارة الطالبات (إضافة/تعديل/حذف).
class HalaqaSelectionScreen extends ConsumerWidget {
  const HalaqaSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final halaqatAsync = ref.watch(halaqatStreamProvider);
    final selectedHalaqa = ref.watch(selectedHalaqaProvider);
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحلقات والطالبات'),
        actions: [
          IconButton(
            onPressed: () => _showCreateHalaqaDialog(context, ref),
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'إنشاء حلقة جديدة',
          ),
        ],
      ),
      body: halaqatAsync.when(
        data: (halaqat) {
          if (halaqat.isEmpty) {
            return Center(
              child: ElevatedButton.icon(
                onPressed: () => _showCreateHalaqaDialog(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('إنشاء حلقة جديدة'),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'الحلقات المتاحة',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  ...halaqat.map((halaqa) {
                    final isSelected = selectedHalaqa?.id == halaqa.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.emeraldGreen
                              : AppColors.forestGreen.withValues(alpha: 0.1),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? AppColors.emeraldGreen
                              : AppColors.emeraldGreen.withValues(alpha: 0.12),
                          foregroundColor: isSelected
                              ? Colors.white
                              : AppColors.emeraldGreen,
                          child: Icon(
                            isSelected ? Icons.check : Icons.menu_book_outlined,
                          ),
                        ),
                        title: Text(
                          halaqa.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: halaqa.description.isNotEmpty
                            ? Text(halaqa.description)
                            : null,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _showEditHalaqaDialog(context, ref, halaqa);
                            } else if (value == 'delete') {
                              _confirmDeleteHalaqa(context, ref, halaqa);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('تعديل الحلقة'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('حذف الحلقة'),
                            ),
                          ],
                        ),
                        onTap: () {
                          ref.read(selectedHalaqaIdProvider.notifier).state =
                              halaqa.id;
                        },
                      ),
                    );
                  }),
                  if (selectedHalaqa != null) ...[
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'طالبات ${selectedHalaqa.name}',
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAddStudentDialog(
                            context,
                            ref,
                            selectedHalaqa.id,
                          ),
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('إضافة طالبة'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _StudentsSection(halaqaId: selectedHalaqa.id),
                  ],
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
      ),
    );
  }

  Future<void> _showCreateHalaqaDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إنشاء حلقة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'اسم الحلقة'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'وصف مختصر'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              final id = await ref
                  .read(halaqaRepositoryProvider)
                  .createHalaqaWithStudents(
                    name: name,
                    description: descController.text,
                    studentNames: const [],
                  );
              ref.read(selectedHalaqaIdProvider.notifier).state = id;
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                await SuccessBottomSheet.show(
                  context,
                  message: 'تم إنشاء الحلقة بنجاح',
                );
              }
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditHalaqaDialog(
    BuildContext context,
    WidgetRef ref,
    HalaqatData halaqa,
  ) async {
    final nameController = TextEditingController(text: halaqa.name);
    final descController = TextEditingController(text: halaqa.description);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل بيانات الحلقة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'اسم الحلقة'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'وصف مختصر'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;
              await ref.read(halaqaRepositoryProvider).updateHalaqa(
                    id: halaqa.id,
                    name: name,
                    description: descController.text,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteHalaqa(
    BuildContext context,
    WidgetRef ref,
    HalaqatData halaqa,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الحلقة'),
        content: Text(
          'هل أنتِ متأكدة من حذف "${halaqa.name}" وجميع سجلاتها؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.absentRed,
            ),
            onPressed: () async {
              await ref.read(halaqaRepositoryProvider).deleteHalaqa(halaqa.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddStudentDialog(
    BuildContext context,
    WidgetRef ref,
    int halaqaId,
  ) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة طالبة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم الطالبة'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              await ref.read(halaqaRepositoryProvider).addStudent(
                    halaqaId: halaqaId,
                    name: name,
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _StudentsSection extends ConsumerWidget {
  const _StudentsSection({required this.halaqaId});

  final int halaqaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(activeStudentsProvider(halaqaId));

    return studentsAsync.when(
      data: (students) {
        if (students.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'لا توجد طالبات في هذه الحلقة بعد.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.forestGreen.withValues(alpha: 0.7),
                    ),
              ),
            ),
          );
        }

        return Column(
          children: students.map((student) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.warmCream,
                  backgroundImage: AssetImage(
                    'assets/images/student_avatar.jpg',
                  ),
                ),
                title: Text(student.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'تعديل الاسم',
                      onPressed: () =>
                          _showEditStudentDialog(context, ref, student),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.absentRed,
                      ),
                      tooltip: 'حذف الطالبة',
                      onPressed: () => ref
                          .read(halaqaRepositoryProvider)
                          .deleteStudent(student.id),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Text('حدث خطأ: $err'),
    );
  }

  Future<void> _showEditStudentDialog(
    BuildContext context,
    WidgetRef ref,
    Student student,
  ) async {
    final controller = TextEditingController(text: student.name);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل اسم الطالبة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم الطالبة'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              await ref.read(halaqaRepositoryProvider).updateStudentName(
                    studentId: student.id,
                    name: name,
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
