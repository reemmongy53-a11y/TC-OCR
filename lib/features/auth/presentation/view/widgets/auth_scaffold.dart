import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';

/// الهيكل المشترك لشاشات الـ auth والـ scan.
/// موبايل: صفحة كاملة (هيدر فوق، زرار تحت).
/// شاشة عريضة (تابلت/ويب/ديسكتوب): كارت متوسّط على خلفية فاتحة.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.bottom,
    this.showBack = false,
    this.headerTrailing,
    this.centerContent = false,
  });

  final Widget child;

  /// بيفضل تحت (زرار + رابط)
  final Widget? bottom;
  final bool showBack;

  /// عنصر في آخر الهيدر (بيتغلب على زرار الرجوع لو الاتنين موجودين)
  final Widget? headerTrailing;

  /// true: المحتوى في نص الشاشة (OTP / نجاح)
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isWide
          ? (isDark ? AppColor.pageBackgroundDark : AppColor.pageBackground)
          : null,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: isWide ? _buildWide(context) : _buildNarrow(),
        ),
      ),
    );
  }

  Widget _header() => AppBrandHeader(
    trailing: headerTrailing ?? (showBack ? const _BackButton() : null),
  );

  Widget _buildNarrow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // فوق: الهيدر (+ المحتوى لو مش متوسّط). تحت: الزرار.
        final top = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _header(),
            const SizedBox(height: 24),
            if (!centerContent) child,
          ],
        );

        final footer = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bottom != null) ...[
              const SizedBox(height: 24),
              bottom!,
            ],
            const SizedBox(height: 24),
          ],
        );

        return SingleChildScrollView(
          child: ResponsiveCenter(
            // ارتفاع أدنى = ارتفاع الشاشة، فـ spaceBetween بيثبّت الفوتر تحت
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  top,
                  if (centerContent) child,
                  footer,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWide(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: scheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                const SizedBox(height: 24),
                child,
                if (bottom != null) ...[
                  const SizedBox(height: 24),
                  bottom!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: MaterialLocalizations.of(context).backButtonTooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.of(context).maybePop(),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.outlineVariant),
          ),
          // الأيقونة بتتقلب لوحدها في RTL
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
      ),
    );
  }
}