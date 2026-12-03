import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../halaqa/presentation/halaqa_providers.dart';

/// شاشة 5: الملخص الذكي (واجهة فقط جاهزة للربط المستقبلي دون AI حالياً).
class SmartSummaryScreen extends ConsumerWidget {
  const SmartSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedHalaqa = ref.watch(selectedHalaqaProvider);
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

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
                  if (selectedHalaqa != null)
                    Text(
                      selectedHalaqa.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.forestGreen.withValues(alpha: 0.7),
                          ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _SummaryCard(
                icon: Icons.insights_outlined,
                title: 'ملخص الأداء العام',
                body:
                    'ستظهر هنا خلاصة ذكية لأداء الطالبات ومعدلات الحفظ والالتزام خلال الفترة المحددة عند تفعيل المساعد الذكي في الإصدار القادم.',
                accentColor: AppColors.emeraldGreen,
              ),
              const SizedBox(height: 12),
              _SummaryCard(
                icon: Icons.notifications_active_outlined,
                title: 'تنبيهات المتابعة',
                body:
                    'سيتم تنبيهك تلقائياً إلى الطالبات اللاتي يحتجن متابعة إضافية أو تكراراً في الغياب بناءً على السجلات المحلية.',
                accentColor: AppColors.harvestGold,
              ),
              const SizedBox(height: 20),
              Card(
                color: AppColors.harvestGold.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.harvestGold,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'هذه الواجهة مهيأة للعرض فقط في نسخة MVP الحالية، وسيتم ربطها بالذكاء الاصطناعي في المرحلة القادمة.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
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
                    color: AppColors.forestGreen.withValues(alpha: 0.8),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
