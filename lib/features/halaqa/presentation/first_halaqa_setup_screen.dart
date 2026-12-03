import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';
import 'halaqa_providers.dart';

/// شاشة 1: إعداد الحلقة الأولى عند فتح التطبيق لأول مرة.
class FirstHalaqaSetupScreen extends ConsumerStatefulWidget {
  const FirstHalaqaSetupScreen({super.key});

  @override
  ConsumerState<FirstHalaqaSetupScreen> createState() =>
      _FirstHalaqaSetupScreenState();
}

class _FirstHalaqaSetupScreenState
    extends ConsumerState<FirstHalaqaSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _studentController = TextEditingController();
  final List<String> _studentNames = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _studentController.dispose();
    super.dispose();
  }

  void _addStudentToList() {
    final name = _studentController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _studentNames.add(name);
      _studentController.clear();
    });
  }

  Future<void> _saveFirstHalaqa() async {
    if (!_formKey.currentState!.validate()) return;
    if (_studentController.text.trim().isNotEmpty) {
      _addStudentToList();
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(halaqaRepositoryProvider);
      final id = await repo.createHalaqaWithStudents(
        name: _nameController.text,
        description: _descriptionController.text,
        studentNames: _studentNames,
      );
      ref.read(selectedHalaqaIdProvider.notifier).state = id;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGreen.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 32,
                        color: AppColors.emeraldGreen,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'مرحباً بك في حصاد',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أعدّي حلقتك الأولى للبدء في متابعة الحضور والحفظ اليومي',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.forestGreen.withValues(alpha: 0.75),
                          ),
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم الحلقة',
                        hintText: 'مثال: حلقة الفجر',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'يرجى إدخال اسم الحلقة';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'وصف مختصر (اختياري)',
                        hintText: 'مثال: حلقة حفظ جزء عمّ',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'الطالبات',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _studentController,
                            decoration: const InputDecoration(
                              hintText: 'أدخلي اسم الطالبة',
                            ),
                            onSubmitted: (_) => _addStudentToList(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _addStudentToList,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.emeraldGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(48, 48),
                          ),
                          icon: const Icon(Icons.add),
                          tooltip: 'إضافة طالبة',
                        ),
                      ],
                    ),
                    if (_studentNames.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(_studentNames.length, (index) {
                          return Chip(
                            label: Text(_studentNames[index]),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color:
                                  AppColors.forestGreen.withValues(alpha: 0.15),
                            ),
                            deleteIcon: const Icon(Icons.close, size: 18),
                            onDeleted: () {
                              setState(() => _studentNames.removeAt(index));
                            },
                          );
                        }),
                      ),
                    ],
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveFirstHalaqa,
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('حفظ الحلقة والبدء'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
