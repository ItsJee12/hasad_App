import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../halaqa/presentation/halaqa_providers.dart';
import '../data/gemini_ai_service.dart';
import 'smart_summary_providers.dart';

/// شاشة 5: الملخص الذكي + محادثة مبسطة للمعلمة (Gemini API + حفظ محلي في Drift).
class SmartSummaryScreen extends ConsumerStatefulWidget {
  const SmartSummaryScreen({super.key});

  @override
  ConsumerState<SmartSummaryScreen> createState() => _SmartSummaryScreenState();
}

class _SmartSummaryScreenState extends ConsumerState<SmartSummaryScreen> {
  final _questionController = TextEditingController();

  static const _quickQuestions = [
    'من تحتاج متابعة هذا الأسبوع؟',
    'ما معدل الحفظ العام للحلقة؟',
    'اقترحي خطة تحفيز للطالبات',
  ];

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _refreshSummary(int halaqaId, String halaqaName) async {
    ref.read(summaryLoadingProvider.notifier).state = true;
    ref.read(summaryErrorProvider.notifier).state = null;
    try {
      await ref.read(smartSummaryRepositoryProvider).refreshSummary(
            halaqaId: halaqaId,
            halaqaName: halaqaName,
          );
    } on AiException catch (e) {
      ref.read(summaryErrorProvider.notifier).state = e.message;
    } catch (_) {
      ref.read(summaryErrorProvider.notifier).state =
          'تعذر تحديث الملخص حالياً. يرجى المحاولة لاحقاً.';
    } finally {
      if (mounted) {
        ref.read(summaryLoadingProvider.notifier).state = false;
      }
    }
  }

  Future<void> _sendQuestion(
    int halaqaId,
    String halaqaName,
    String rawQuestion,
  ) async {
    final question = rawQuestion.trim();
    if (question.isEmpty) return;

    _questionController.clear();
    final current = ref.read(chatMessagesProvider(halaqaId));
    ref.read(chatMessagesProvider(halaqaId).notifier).state = [
      ...current,
      ChatMessage(text: question, isUser: true),
    ];
    ref.read(chatLoadingProvider.notifier).state = true;

    try {
      final answer = await ref.read(smartSummaryRepositoryProvider).askQuestion(
            halaqaId: halaqaId,
            halaqaName: halaqaName,
            question: question,
          );
      final updated = ref.read(chatMessagesProvider(halaqaId));
      ref.read(chatMessagesProvider(halaqaId).notifier).state = [
        ...updated,
        ChatMessage(text: answer, isUser: false),
      ];
    } on AiException catch (e) {
      final updated = ref.read(chatMessagesProvider(halaqaId));
      ref.read(chatMessagesProvider(halaqaId).notifier).state = [
        ...updated,
        ChatMessage(text: e.message, isUser: false),
      ];
    } finally {
      if (mounted) {
        ref.read(chatLoadingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedHalaqa = ref.watch(selectedHalaqaProvider);
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

    if (selectedHalaqa == null) {
      return const Scaffold(
        body: Center(child: Text('يرجى اختيار حلقة أولاً')),
      );
    }

    final savedSummaryAsync =
        ref.watch(savedAiSummaryProvider(selectedHalaqa.id));
    final isLoading = ref.watch(summaryLoadingProvider);
    final errorMessage = ref.watch(summaryErrorProvider);
    final messages = ref.watch(chatMessagesProvider(selectedHalaqa.id));
    final isChatLoading = ref.watch(chatLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملخص الذكي'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.harvestGold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.harvestGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: AppColors.harvestGold,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'تحليل ذكي',
                          style: TextStyle(
                            color: AppColors.forestGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => _refreshSummary(
                              selectedHalaqa.id,
                              selectedHalaqa.name,
                            ),
                    icon: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(isLoading ? 'جاري التحليل...' : 'تحديث الملخص'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Card(
                  color: AppColors.harvestGold.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_outlined,
                          color: AppColors.harvestGold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            errorMessage,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              savedSummaryAsync.when(
                data: (saved) {
                  final summaryText = saved?.summaryText ??
                      'اضغطي على "تحديث الملخص" لتحليل أداء ${selectedHalaqa.name} خلال آخر 7 أيام.';
                  final alertsText = saved?.alertsText ??
                      'ستظهر هنا تنبيهات المتابعة للطالبات اللاتي يحتجن دعماً إضافياً.';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (saved != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'آخر تحديث: ${DateFormatter.toShortArabic(saved.updatedAt)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.forestGreen
                                      .withValues(alpha: 0.65),
                                ),
                          ),
                        ),
                      _SummaryCard(
                        icon: Icons.insights_outlined,
                        title: 'ملخص الأداء العام',
                        body: summaryText,
                        accentColor: AppColors.emeraldGreen,
                      ),
                      const SizedBox(height: 12),
                      _SummaryCard(
                        icon: Icons.notifications_active_outlined,
                        title: 'تنبيهات المتابعة',
                        body: alertsText,
                        accentColor: AppColors.harvestGold,
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('حدث خطأ: $err'),
              ),
              const SizedBox(height: 24),
              Text(
                'اسألي المساعد الذكي',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickQuestions.map((q) {
                  return ActionChip(
                    label: Text(q),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: AppColors.emeraldGreen.withValues(alpha: 0.25),
                    ),
                    onPressed: isChatLoading
                        ? null
                        : () => _sendQuestion(
                              selectedHalaqa.id,
                              selectedHalaqa.name,
                              q,
                            ),
                  );
                }).toList(),
              ),
              if (messages.isNotEmpty) ...[
                const SizedBox(height: 14),
                ...messages.map((msg) {
                  return Align(
                    alignment: msg.isUser
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      constraints: BoxConstraints(maxWidth: maxWidth * 0.85),
                      decoration: BoxDecoration(
                        color: msg.isUser
                            ? AppColors.emeraldGreen
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: msg.isUser
                            ? null
                            : Border.all(
                                color: AppColors.forestGreen
                                    .withValues(alpha: 0.12),
                              ),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isUser
                              ? Colors.white
                              : AppColors.forestGreen,
                          height: 1.5,
                        ),
                      ),
                    ),
                  );
                }),
              ],
              if (isChatLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(
                    color: AppColors.emeraldGreen,
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _questionController,
                      decoration: const InputDecoration(
                        hintText: 'اكتبي سؤالك عن الحلقة أو الطالبات...',
                      ),
                      onSubmitted: (val) => _sendQuestion(
                        selectedHalaqa.id,
                        selectedHalaqa.name,
                        val,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: isChatLoading
                        ? null
                        : () => _sendQuestion(
                              selectedHalaqa.id,
                              selectedHalaqa.name,
                              _questionController.text,
                            ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.emeraldGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.send),
                    tooltip: 'إرسال',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: accentColor.withValues(alpha: 0.14),
                  foregroundColor: accentColor,
                  child: Icon(icon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    color: AppColors.forestGreen.withValues(alpha: 0.85),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
