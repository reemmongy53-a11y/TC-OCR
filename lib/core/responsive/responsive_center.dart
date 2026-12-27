
import 'package:material_ui/material_ui.dart';

abstract class Breakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
}

/// بيوسّط المحتوى ويحدد أقصى عرض له، وبيظبط الـ padding حسب عرض الشاشة.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 480,
  });

  final Widget child;
  final double maxWidth;

  static double horizontalPadding(double width) =>
      width < Breakpoints.tablet ? 24 : 32;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding(width)),
          child: child,
        ),
      ),
    );
  }
}