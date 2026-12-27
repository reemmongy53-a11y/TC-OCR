import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/auth/presentation/view/login_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

class ResetSuccessScreen extends StatelessWidget {
  const ResetSuccessScreen({super.key});

  void _backToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appName = LocaleKeys.appName.tr();

    // مفيش رجوع لشاشة الباسورد بعد النجاح، المخرج الوحيد هو "Back to Login"
    return PopScope(
      canPop: false,
      child: AuthScaffold(
        centerContent: true,
        bottom: AuthSubmitButton(
          label: LocaleKeys.backToLogin.tr(),
          onPressed: () => _backToLogin(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? AppColor.success.withValues(alpha: 0.2)
                    : AppColor.successTint,
              ),
              child: Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.success,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 28),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AuthTitle(
              centered: true,
              title: LocaleKeys.resetSuccessTitle.tr(),
              subtitle: LocaleKeys.resetSuccessSubtitle
                  .tr(namedArgs: {'app': appName}),
            ),
          ],
        ),
      ),
    );
  }
}
