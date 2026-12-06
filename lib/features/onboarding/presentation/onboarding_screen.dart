import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';
import '../data/onboarding_storage.dart';
import 'widgets/onboarding_page_item.dart';

/// شاشات التعريف بالتطبيق (3 شاشات حديثة) تظهر للمستخدم في أول تشغيل فقط.
/// تلتزم بألوان هوية حصاد وخط ثمانية حصرياً، مع تصميم بطاقة متداخلة فوق الصورة.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.nextScreenBuilder,
  });

  final WidgetBuilder nextScreenBuilder;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'تحضير سريع ومنظّم',
      description:
          'سجّل حضور وغياب طلاب الحلقة بلمسة واحدة وبواجهة مريحة وسريعة.',
      imagePath: 'assets/images/onboarding_halaqah.jpg',
    ),
    OnboardingPageData(
      title: 'متابعة دقيقة ومستمرة',
      description:
          'تابع نسب الحضور والالتزام لكل طالب ولكل حلقة عبر تقارير مرئية مبسّطة.',
      imagePath: 'assets/images/onboarding_quran.jpg',
    ),
    OnboardingPageData(
      title: 'ملخص ذكي لحلقتك',
      description:
          'احصل على قراءة ذكية لأداء الحلقة وتوصيات عملية تدعم متابعتك اليومية.',
      imagePath: 'assets/images/onboarding_circle.jpg',
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  Future<void> _completeOnboarding() async {
    await OnboardingStorage.markCompleted();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (routeContext, _, _) =>
            widget.nextScreenBuilder(routeContext),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);
    final maxWidth = ResponsiveHelper.maxContentWidth(context);

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              children: [
                // الشريط العلوي: الشعار وزر تخطي
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 28 : 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: _completeOnboarding,
                        style: TextButton.styleFrom(
                          foregroundColor:
                              AppColors.forestGreen.withValues(alpha: 0.75),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        child: const Text(
                          'تخطي',
                          style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/hasad_logo.png',
                          height: 36,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),

                // محتوى الصفحات الثلاث
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return OnboardingPageItem(
                        data: _pages[index],
                        currentPage: _currentPage,
                        totalPages: _pages.length,
                        isLastPage: _isLastPage,
                        onNext: _isLastPage
                            ? _completeOnboarding
                            : () => _goToPage(_currentPage + 1),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
