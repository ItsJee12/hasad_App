import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../onboarding/data/onboarding_storage.dart';
import '../../onboarding/presentation/onboarding_screen.dart';

/// شاشة البداية لتطبيق حصاد.
/// تظهر فوراً بخلفية خضراء مطابقة للون الأيقونة والشعار، مع كلمة "حصاد" في المنتصف
/// ونص ترحيبي بتوهج وأنيميشن خفيف بألوان التطبيق لمدة 3 ثوانٍ،
/// ثم تنتقل إلى شاشات الـ Onboarding في أول تشغيل أو إلى صفحة التحضير مباشرة.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.nextScreenBuilder,
  });

  final WidgetBuilder nextScreenBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _glowController;

  late final Animation<double> _titleOpacity;
  late final Animation<double> _titleScale;
  late final Animation<double> _subtitleOpacity;
  late final Animation<Offset> _subtitleSlide;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );

    _titleScale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
      ),
    );

    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.25, end: 0.85).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );

    _startFlow();
  }

  Future<void> _startFlow() async {
    _introController.forward();

    final results = await Future.wait([
      Future<void>.delayed(const Duration(seconds: 3)),
      OnboardingStorage.isCompleted(),
    ]);

    if (!mounted) return;
    final completed = results[1] as bool;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (routeContext, _, _) => completed
            ? widget.nextScreenBuilder(routeContext)
            : OnboardingScreen(nextScreenBuilder: widget.nextScreenBuilder),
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

  @override
  void dispose() {
    _introController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveHelper.isTablet(context);

    return Scaffold(
      backgroundColor: AppColors.forestGreen,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // كلمة "حصاد" في المنتصف بلون الشعار الذهبي
                FadeTransition(
                  opacity: _titleOpacity,
                  child: ScaleTransition(
                    scale: _titleScale,
                    child: Text(
                      'حصاد',
                      style: TextStyle(
                        fontFamily: 'Thmanyah',
                        fontSize: isTablet ? 72 : 58,
                        fontWeight: FontWeight.w900,
                        color: AppColors.harvestGold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // نص فرعي بأنيميشن خفيف وتوهج من ألوان التطبيق
                FadeTransition(
                  opacity: _subtitleOpacity,
                  child: SlideTransition(
                    position: _subtitleSlide,
                    child: AnimatedBuilder(
                      animation: _glowAnimation,
                      builder: (context, child) {
                        final glow = _glowAnimation.value;
                        return Text(
                          'إدارة ذكية لحلقات التحفيظ',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Thmanyah',
                            fontSize: isTablet ? 20 : 17,
                            fontWeight: FontWeight.w500,
                            color: AppColors.warmCream,
                            letterSpacing: 0.3,
                            shadows: [
                              Shadow(
                                color: AppColors.harvestGold
                                    .withValues(alpha: glow * 0.65),
                                blurRadius: 14 + (glow * 10),
                              ),
                              Shadow(
                                color: AppColors.emeraldGreen
                                    .withValues(alpha: glow * 0.5),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
