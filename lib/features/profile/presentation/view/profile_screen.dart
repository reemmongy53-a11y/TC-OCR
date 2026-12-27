import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/app_languages.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/view/login_screen.dart';
import 'package:scan_project/features/language/presentation/view/language_screen.dart';
import 'package:scan_project/features/theme/presentation/cubit/theme_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(LocaleKeys.logoutConfirmTitle.tr()),
        content: Text(LocaleKeys.logoutConfirmMessage.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(LocaleKeys.cancel.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            // minimumSize صريح: الثيم بيفرض عرض لا نهائي على الأزرار
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: Text(LocaleKeys.profileLogOut.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<AuthRepository>().logout();
    if (!context.mounted) return;

    // مسح كل الشاشات: المستخدم مايقدرش يرجع لحسابه بزرار الرجوع
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    final scheme = Theme.of(context).colorScheme;

    final user = context.read<AuthRepository>().currentUser;
    final fullName = user?.fullName.trim() ?? '';
    final name = fullName.isNotEmpty ? fullName : (user?.username ?? '');
    final email = user?.email ?? '';
    final department = user?.department;

    final languageCode = context.locale.languageCode;
    final languageName = AppLanguages.supported
        .firstWhere(
          (l) => l.code == languageCode,
      orElse: () => AppLanguages.supported.first,
    )
        .nativeName;

    return ColoredBox(
      color: scheme.surface,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: ResponsiveCenter(
            maxWidth: 560,
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppBrandHeader(),
                  const SizedBox(height: 20),
                  _ProfileHeader(name: name, department: department),
                  const SizedBox(height: 24),

                  // ===== Account =====
                  _SectionLabel(LocaleKeys.profileAccount.tr()),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    rows: [
                      _SettingRow(
                        icon: Icons.mail_outline,
                        label: LocaleKeys.profileAccount.tr(),
                        trailing: Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // الإيميل دايماً من الشمال لليمين حتى في العربي
                          textDirection: TextDirection.ltr,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.business_outlined,
                        label: LocaleKeys.profileDepartment.tr(),
                        trailing: Text(
                          department ?? '—',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ===== Preferences =====
                  _SectionLabel(LocaleKeys.profilePreferences.tr()),
                  const SizedBox(height: 8),
                  _SettingsCard(
                    rows: [
                      _SettingRow(
                        icon: Icons.language,
                        label: LocaleKeys.profileLanguage.tr(),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LanguageScreen(),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              languageName,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(width: 6),
                            // بتتقلب لوحدها في RTL
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                      _SettingRow(
                        icon: Icons.dark_mode_outlined,
                        label: LocaleKeys.profileDarkTheme.tr(),
                        trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, mode) => Switch(
                            value: mode == ThemeMode.dark,
                            onChanged: (value) =>
                                context.read<ThemeCubit>().setDark(value),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ===== Log out =====
                  FilledButton.icon(
                    onPressed: () => _logout(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.primary,
                    ),
                    icon: const Icon(Icons.logout, size: 20),
                    label: Text(LocaleKeys.profileLogOut.tr()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.name, required this.department});

  final String name;
  final String? department;

  String get _initials {
    final parts =
    name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length < 2 ? word.length : 2).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: scheme.primary,
            child: Text(
              _initials,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: scheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (department != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                LocaleKeys.departmentSuffix
                    .tr(namedArgs: {'name': department!}),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // الحروف الكبيرة في الإنجليزي بس (التركي ليه قواعد خاصة للحرف i)
    final label =
    context.locale.languageCode == 'en' ? text.toUpperCase() : text;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// كارت فيه صفوف بينها فواصل
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
