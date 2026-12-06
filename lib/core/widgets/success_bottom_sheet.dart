import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// نافذة نجاح منبثقة من الأسفل مع أنيميشن علامة صح وشرارات احتفالية بألوان حصاد.
class SuccessBottomSheet extends StatefulWidget {
  const SuccessBottomSheet({
    super.key,
    required this.message,
    this.title = 'تم بنجاح',
    this.buttonText = 'تم',
  });

  final String title;
  final String message;
  final String buttonText;

  static Future<void> show(
    BuildContext context, {
    required String message,
    String title = 'تم بنجاح',
    String buttonText = 'تم',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SuccessBottomSheet(
        title: title,
        message: message,
        buttonText: buttonText,
      ),
    );
  }

  @override
  State<SuccessBottomSheet> createState() => _SuccessBottomSheetState();
}

class _SuccessBottomSheetState extends State<SuccessBottomSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _checkProgress;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _burstProgress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _scaleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _checkProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _burstProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        28,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // علامة الصح المتحركة مع الشرارات الاحتفالية
          SizedBox(
            width: 132,
            height: 132,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SuccessBurstPainter(
                    checkProgress: _checkProgress.value,
                    scale: _scaleAnimation.value,
                    burstProgress: _burstProgress.value,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.forestGreen,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Thmanyah',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.forestGreen.withValues(alpha: 0.72),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                widget.buttonText,
                style: const TextStyle(
                  fontFamily: 'Thmanyah',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessBurstPainter extends CustomPainter {
  const _SuccessBurstPainter({
    required this.checkProgress,
    required this.scale,
    required this.burstProgress,
  });

  final double checkProgress;
  final double scale;
  final double burstProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // رسم الشرارات الاحتفالية حول علامة الصح
    if (burstProgress > 0) {
      final colors = [
        AppColors.harvestGold,
        AppColors.emeraldGreen,
        AppColors.forestGreen,
        AppColors.harvestGold,
      ];
      const rayCount = 12;
      final fade = (1.0 - (burstProgress - 0.55).clamp(0.0, 0.45) / 0.45);

      for (int i = 0; i < rayCount; i++) {
        final angle = (i * 2 * math.pi / rayCount) - (math.pi / 2);
        final innerR = 32.0 + (burstProgress * 18.0);
        final outerR = innerR + (i.isEven ? 14.0 : 9.0) * (1.0 - burstProgress * 0.3);

        final p1 = Offset(
          center.dx + math.cos(angle) * innerR,
          center.dy + math.sin(angle) * innerR,
        );
        final p2 = Offset(
          center.dx + math.cos(angle) * outerR,
          center.dy + math.sin(angle) * outerR,
        );

        final rayPaint = Paint()
          ..color = colors[i % colors.length].withValues(alpha: fade * 0.9)
          ..strokeWidth = i.isEven ? 4.0 : 2.8
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(p1, p2, rayPaint);
      }
    }

    // خلفية دائرية خضراء ناعمة
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);

    final bgPaint = Paint()
      ..color = AppColors.emeraldGreen.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, 34, bgPaint);

    // رسم علامة الصح تدريجياً
    if (checkProgress > 0) {
      final pStart = const Offset(-14, 1);
      final pMid = const Offset(-4, 11);
      final pEnd = const Offset(15, -10);

      final checkPath = Path()..moveTo(pStart.dx, pStart.dy);
      if (checkProgress < 0.45) {
        final t = checkProgress / 0.45;
        checkPath.lineTo(
          pStart.dx + (pMid.dx - pStart.dx) * t,
          pStart.dy + (pMid.dy - pStart.dy) * t,
        );
      } else {
        checkPath.lineTo(pMid.dx, pMid.dy);
        final t = (checkProgress - 0.45) / 0.55;
        checkPath.lineTo(
          pMid.dx + (pEnd.dx - pMid.dx) * t,
          pMid.dy + (pEnd.dy - pMid.dy) * t,
        );
      }

      final checkPaint = Paint()
        ..color = AppColors.emeraldGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(checkPath, checkPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SuccessBurstPainter oldDelegate) {
    return oldDelegate.checkProgress != checkProgress ||
        oldDelegate.scale != scale ||
        oldDelegate.burstProgress != burstProgress;
  }
}
