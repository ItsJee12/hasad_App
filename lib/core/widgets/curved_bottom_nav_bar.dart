import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// عنصر في شريط التنقل السفلي المنحني.
class CurvedNavItem {
  const CurvedNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// شريط تنقل سفلي منحني متحرك بألوان هوية حصاد.
/// يظهر انحناءً علوياً ودائرة ملوّنة تتحرك بسلاسة نحو الأيقونة المختارة.
class CurvedBottomNavBar extends StatelessWidget {
  const CurvedBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<CurvedNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double _barHeight = 66.0;
  static const double _bumpHeight = 16.0;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final targetSlot = isRtl
        ? (items.length - 1 - currentIndex).toDouble()
        : currentIndex.toDouble();

    return SafeArea(
      top: false,
      child: SizedBox(
        height: _barHeight + _bumpHeight,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetSlot),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          builder: (context, animatedSlot, _) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // الخلفية المنحنية المتحركة
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CurvedBarPainter(
                      itemCount: items.length,
                      animatedSlot: animatedSlot,
                      bumpHeight: _bumpHeight,
                      barColor: Colors.white,
                      shadowColor: AppColors.forestGreen.withValues(
                        alpha: 0.10,
                      ),
                    ),
                  ),
                ),

                // صف الأيقونات
                Positioned(
                  left: 0,
                  right: 0,
                  top: _bumpHeight,
                  bottom: 0,
                  child: Row(
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      final isSelected = index == currentIndex;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(index),
                          child: Semantics(
                            label: item.label,
                            selected: isSelected,
                            button: true,
                            child: Center(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                width: isSelected ? 48 : 40,
                                height: isSelected ? 48 : 40,
                                transform: Matrix4.translationValues(
                                  0,
                                  isSelected ? -14.0 : 0.0,
                                  0,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? AppColors.emeraldGreen
                                      : Colors.transparent,
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.emeraldGreen
                                                .withValues(alpha: 0.32),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Icon(
                                  isSelected ? item.selectedIcon : item.icon,
                                  size: isSelected ? 25 : 24,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.forestGreen.withValues(
                                          alpha: 0.55,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CurvedBarPainter extends CustomPainter {
  const _CurvedBarPainter({
    required this.itemCount,
    required this.animatedSlot,
    required this.bumpHeight,
    required this.barColor,
    required this.shadowColor,
  });

  final int itemCount;
  final double animatedSlot;
  final double bumpHeight;
  final Color barColor;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final itemWidth = size.width / itemCount;
    final centerX = (animatedSlot + 0.5) * itemWidth;
    final bumpHalfWidth = (itemWidth * 0.55).clamp(38.0, 56.0);

    final path = Path()
      ..moveTo(0, bumpHeight)
      ..lineTo(centerX - bumpHalfWidth, bumpHeight)
      ..cubicTo(
        centerX - bumpHalfWidth * 0.55,
        bumpHeight,
        centerX - bumpHalfWidth * 0.45,
        0,
        centerX,
        0,
      )
      ..cubicTo(
        centerX + bumpHalfWidth * 0.45,
        0,
        centerX + bumpHalfWidth * 0.55,
        bumpHeight,
        centerX + bumpHalfWidth,
        bumpHeight,
      )
      ..lineTo(size.width, bumpHeight)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawShadow(path, shadowColor, 10, false);

    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvedBarPainter oldDelegate) {
    return oldDelegate.animatedSlot != animatedSlot ||
        oldDelegate.itemCount != itemCount ||
        oldDelegate.barColor != barColor;
  }
}
