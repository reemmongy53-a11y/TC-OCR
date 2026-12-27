
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_image.dart';
import 'package:scan_project/core/localization/locale_keys.dart';

class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({super.key, this.trailing});

  /// عنصر في آخر الصف (زي زرار الرجوع)
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Image.asset(AppImage.logo, height: 32),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            LocaleKeys.appName.tr(),
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}