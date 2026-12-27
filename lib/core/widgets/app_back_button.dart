import 'package:material_ui/material_ui.dart';

/// زرار الرجوع المربع اللي في التصميم. الأيقونة بتتقلب لوحدها في RTL.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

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
          child: const Icon(Icons.arrow_back_ios_new, size: 16),
        ),
      ),
    );
  }
}
