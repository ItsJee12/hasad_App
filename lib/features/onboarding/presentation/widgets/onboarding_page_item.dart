import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive_helper.dart';

/// نموذج بيانات صفحة واحدة في شاشات التعريف بالتطبيق.
class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.imagePath,
  });

  final String title;
  final String description;
  final String imagePath;
}

/// عنصر عرض صفحة واحدة من شاشات الـ Onboarding بتصميم بطاقة متداخلة فوق الصورة (Stack).
class OnboardingPageItem extends StatelessWidget {
  const OnboardingPageItem({
    super.key,
    required this.data,
    required this.currentPage,
    required this.totalPages,
    required this.isLastPage,
    required this.onNext,
  });

  final OnboardingPageData data;
  final int currentPage;
  final int totalPages;
  final bool isLastPage;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);
    final titleSize = isTablet ? 26.0 : 22.0;
    final descSize = isTablet ? 16.0 : 14.5;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 36 : 20,
        vertical: 8,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalHeight = constraints.maxHeight;
          final imageHeight = totalHeight * 0.58;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // الصورة في الأعلى داخل إطار بزوايا دائرية
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: imageHeight,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.forestGreen.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          data.imagePath,
                          fit: BoxFit.cover,
                        ),
                        // تدرج خفيف في الأسفل لدمج الصورة بسلاسة مع البطاقة
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.forestGreen.withValues(alpha: 0.18),
                              ],
                              stops: const [0.55, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // البطاقة البيضاء المتداخلة فوق الصورة (Stack)
              Positioned(
                top: imageHeight - 44,
                left: 12,
                right: 12,
                bottom: 8,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    isTablet ? 32 : 22,
                    22,
                    isTablet ? 32 : 22,
                    20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.forestGreen.withValues(alpha: 0.08),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // مؤشر الصفحات داخل البطاقة
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(totalPages, (index) {
                          final isActive = index == currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 24 : 8,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.emeraldGreen
                                  : AppColors.emeraldGreen.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),

                      // العنوان والوصف
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            data.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: titleSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestGreen,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            data.description,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Thmanyah',
                              fontSize: descSize,
                              fontWeight: FontWeight.w400,
                              color:
                                  AppColors.forestGreen.withValues(alpha: 0.72),
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),

                      // زر السهم الدائري (أو ابدأ الآن في الصفحة الأخيرة)
                      GestureDetector(
                        onTap: onNext,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          width: isLastPage ? 156 : 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.emeraldGreen,
                            borderRadius: BorderRadius.circular(29),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.emeraldGreen
                                    .withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isLastPage
                                ? const Text(
                                    'ابدأ الآن',
                                    style: TextStyle(
                                      fontFamily: 'Thmanyah',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
