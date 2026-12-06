import 'dart:async';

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
  bool _showRefreshHint = false;
  Timer? _hintCycleTimer;
  Timer? _hintHideTimer;

  static const _quickQuestions = [
    'من تحتاج متابعة هذا الأسبوع؟',
    'ما معدل الحفظ العام للحلقة؟',
    'اقترحي خطة تحفيز للطالبات',
  ];

  @override
  void initState() {
    super.initState();
    _triggerRefreshHint();
    _hintCycleTimer = Timer.periodic(
      const Duration(minutes: 2),
      (_) => _triggerRefreshHint(),
    );
  }

  void _triggerRefreshHint() {
    if (!mounted) return;
    _hintHideTimer?.cancel();
    setState(() => _showRefreshHint = true);
    _hintHideTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() => _showRefreshHint = false);
      }
    });
  }

  @override
  void dispose() {
    _hintCycleTimer?.cancel();
    _hintHideTimer?.cancel();
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _refreshSummary(int halaqaId, String halaqaName) async {
    ref.read(summaryLoadingProvider.notifier).state = true;
    ref.read(summaryErrorProvider.notifier).state = null;
    try {
      await ref
          .read(smartSummaryRepositoryProvider)
          .refreshSummary(halaqaId: halaqaId, halaqaName: halaqaName);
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
      final answer = await ref
          .read(smartSummaryRepositoryProvider)
          .askQuestion(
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

    final savedSummaryAsync = ref.watch(
      savedAiSummaryProvider(selectedHalaqa.id),
    );
    final isLoading = ref.watch(summaryLoadingProvider);
    final errorMessage = ref.watch(summaryErrorProvider);
    final messages = ref.watch(chatMessagesProvider(selectedHalaqa.id));
    final isChatLoading = ref.watch(chatLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إسأل نور'),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedOpacity(
                opacity: _showRefreshHint && !isLoading ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.harvestGold.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.harvestGold.withValues(alpha: 0.55),
                      ),
                    ),
                    child: const Text(
                      'تحديث',
                      style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.forestGreen,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'تحديث الملخص',
                onPressed: isLoading
                    ? null
                    : () => _refreshSummary(
                        selectedHalaqa.id,
                        selectedHalaqa.name,
                      ),
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.emeraldGreen,
                        ),
                      )
                    : const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.forestGreen,
                      ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  children: [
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
              const SizedBox(height: 8),
              _NoorGreetingCard(halaqaName: selectedHalaqa.name),
              savedSummaryAsync.when(
                data: (saved) {
                  if (saved == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'آخر تحديث: ${DateFormatter.toShortArabic(saved.updatedAt)}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.forestGreen.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                          ),
                        ),
                        _SummaryCard(
                          icon: Icons.insights_outlined,
                          title: 'ملخص الأداء العام',
                          body: saved.summaryText,
                          accentColor: AppColors.emeraldGreen,
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('حدث خطأ: $err'),
                ),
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
                                color: AppColors.forestGreen.withValues(
                                  alpha: 0.12,
                                ),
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
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _TypingDotsIndicator(),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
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

/// بطاقة الترحيب الخاصة بالمساعدة الذكية "نُور".
class _NoorGreetingCard extends StatelessWidget {
  const _NoorGreetingCard({required this.halaqaName});

  final String halaqaName;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);
    final avatarSize = isTablet ? 64.0 : 54.0;

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppColors.emeraldGreen.withValues(alpha: 0.14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.harvestGold.withValues(alpha: 0.7),
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/noor_avatar.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'نُور..',
                    style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emeraldGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'السلام عليكم! أنا نُور، مساعدتك الذكية في حصاد.',
                    style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.forestGreen,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ماذا تريد أن تعرف عن أداء حلقة $halaqaName؟',
                    style: TextStyle(
                      fontFamily: 'Thmanyah',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.forestGreen.withValues(alpha: 0.75),
                      height: 1.5,
                    ),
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

/// مؤشر ثلاث نقاط متحركة (أخضر يتحول للذهبي) للدلالة على أن المساعد يكتب الآن.
class _TypingDotsIndicator extends StatefulWidget {
  const _TypingDotsIndicator();

  @override
  State<_TypingDotsIndicator> createState() => _TypingDotsIndicatorState();
}

class _TypingDotsIndicatorState extends State<_TypingDotsIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.forestGreen.withValues(alpha: 0.12),
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (index) {
              final phase = (_controller.value - index * 0.2) % 1.0;
              final wave = (phase < 0.5) ? (phase * 2) : ((1.0 - phase) * 2);
              final color = Color.lerp(
                AppColors.emeraldGreen,
                AppColors.harvestGold,
                wave,
              )!;

              return Transform.translate(
                offset: Offset(0, -3.5 * wave),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
