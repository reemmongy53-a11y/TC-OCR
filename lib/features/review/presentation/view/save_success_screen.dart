import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/presentation/view/document_details_screen.dart';

class SaveSuccessScreen extends StatelessWidget {
  const SaveSuccessScreen({super.key, required this.document});

  final DocumentEntity document;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // مفيش رجوع لشاشة المراجعة بعد الحفظ، المخرج هو الأزرار
    return PopScope(
      canPop: false,
      child: AuthScaffold(
        centerContent: true,
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthSubmitButton(
              label: LocaleKeys.documentDetails.tr(),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DocumentDetailsScreen(document: document),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                style: FilledButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
                child: Text(LocaleKeys.returnHome.tr()),
              ),
            ),
          ],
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
              title: LocaleKeys.savedTitle.tr(),
              subtitle: LocaleKeys.savedMessage.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
