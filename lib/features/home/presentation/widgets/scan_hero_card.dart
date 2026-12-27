
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/localization/locale_keys.dart';

/// كارت Scan Document بنفس تصميم Stitch
class ScanHeroCard extends StatefulWidget {
  const ScanHeroCard({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  State<ScanHeroCard> createState() => _ScanHeroCardState();
}

class _ScanHeroCardState extends State<ScanHeroCard>
    with SingleTickerProviderStateMixin {
  // نص دورة 1.2 ثانية رايح ونص جاي = 2.4 زي التصميم
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _animation =
  CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // لو المستخدم قافل الحركة من إعدادات الجهاز، الأيقونة تفضل ثابتة
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // عشان النصوص تتحدث لما اللغة تتغير
    context.locale;

    final theme = Theme.of(context);
    final radius = BorderRadius.circular(28);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment(-0.6, -1),
          end: Alignment(0.6, 1),
          colors: [Color(0xFF9B0A22), AppColor.red, Color(0xFFE01E3C)],
          stops: [0, 0.52, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.red.withValues(alpha: 0.4),
            blurRadius: 38,
            spreadRadius: -12,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        clipBehavior: Clip.antiAlias,
        borderRadius: radius,
        // الكارت كله زرار، زي التصميم
        child: InkWell(
          onTap: widget.onStart,
          child: CustomPaint(
            painter: const _DocumentsPainter(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: CustomPaint(
                painter: const _DashedBorderPainter(),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(64, 64),
                        painter: _ScanIconPainter(_animation),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        LocaleKeys.scanDocument.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        LocaleKeys.scanDocumentSubtitle.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: const ShapeDecoration(
                          color: Colors.white,
                          shape: StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              LocaleKeys.startScanning.tr(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColor.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: AppColor.red,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// مستندات خفيفة مايلة في الأربع أركان
class _DocumentsPainter extends CustomPainter {
  const _DocumentsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    void document(
        Offset origin,
        Size docSize,
        double degrees, [
          List<(Offset, Offset)> lines = const [],
        ]) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.rotate(degrees * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & docSize,
          const Radius.circular(6),
        ),
        paint,
      );
      canvas.restore();
      for (final (from, to) in lines) {
        canvas.drawLine(origin + from, origin + to, paint);
      }
    }

    // المواضع محسوبة من الأركان عشان تظبط على أي عرض
    final w = size.width;
    final h = size.height;
    document(const Offset(18, 20), const Size(46, 58), -10, const [
      (Offset(8, 16), Offset(32, 12)),
      (Offset(10, 25), Offset(36, 21)),
    ]);
    document(Offset(w - 68, 26), const Size(48, 62), 12, const [
      (Offset(8, 18), Offset(34, 23)),
      (Offset(6, 27), Offset(28, 31)),
    ]);
    document(Offset(w - 86, h - 78), const Size(52, 64), -8);
    document(Offset(28, h - 82), const Size(42, 54), 8);
  }

  @override
  bool shouldRepaint(_DocumentsPainter oldDelegate) => false;
}

/// الإطار المتقطع (شكل الخياطة)
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(22)),
      );

    // Flutter مفيهوش border متقطع جاهز، فبنرسم شرطة ونسيب مسافة
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 8) {
        canvas.drawPath(metric.extractPath(start, start + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}

/// إطار الاسكان وجواه ورقة وخط بيمسح فوق وتحت
class _ScanIconPainter extends CustomPainter {
  _ScanIconPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    canvas.scale(size.width / 60);

    Paint stroke(double width, double alpha) => Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    const corner = Radius.circular(3);

    // الأركان الأربعة بتكبر سنة وترجع
    final brackets = Path()
      ..moveTo(10, 21)
      ..lineTo(10, 13)
      ..arcToPoint(const Offset(13, 10), radius: corner)
      ..lineTo(21, 10)
      ..moveTo(50, 21)
      ..lineTo(50, 13)
      ..arcToPoint(const Offset(47, 10), radius: corner, clockwise: false)
      ..lineTo(39, 10)
      ..moveTo(10, 39)
      ..lineTo(10, 47)
      ..arcToPoint(const Offset(13, 50), radius: corner, clockwise: false)
      ..lineTo(21, 50)
      ..moveTo(50, 39)
      ..lineTo(50, 47)
      ..arcToPoint(const Offset(47, 50), radius: corner)
      ..lineTo(39, 50);

    canvas.save();
    canvas.translate(30, 30);
    canvas.scale(1 + 0.05 * t);
    canvas.translate(-30, -30);
    canvas.drawPath(brackets, stroke(2.5, 0.92 + 0.08 * t));
    canvas.restore();

    // الورقة والسطور
    final paper = stroke(1.5, 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(20, 17, 20, 26), corner),
      paper,
    );
    canvas.drawLine(const Offset(24, 24), const Offset(34, 24), paper);
    canvas.drawLine(const Offset(24, 29), const Offset(36, 29), paper);
    canvas.drawLine(const Offset(24, 34), const Offset(31, 34), paper);

    // خط المسح
    final y = 30 - 14 + 28 * t;
    canvas.drawLine(
      Offset(13, y),
      Offset(47, y),
      stroke(2.2, 0.85 + 0.15 * t),
    );
  }

  @override
  bool shouldRepaint(_ScanIconPainter oldDelegate) => false;
}