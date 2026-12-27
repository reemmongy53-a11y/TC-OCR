import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/localization/app_languages.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';
import 'package:scan_project/features/auth/presentation/view/login_screen.dart';
import 'package:scan_project/features/language/presentation/cubit/language_cubit.dart';
import 'package:scan_project/features/language/presentation/cubit/language_state.dart';
import 'package:scan_project/features/language/presentation/view/widgets/language_option_tile.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, this.isFirstLaunch = false});

  /// true: أول تشغيل -> بعد الحفظ نروح للـ Login
  /// false: جاية من الإعدادات -> بعد الحفظ نرجع
  final bool isFirstLaunch;

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتبني من جديد لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    return BlocListener<LanguageCubit, LanguageState>(
      listenWhen: (prev, curr) =>
      prev.status != curr.status && curr.status == LanguageStatus.saved,
      listener: (context, state) {
        if (isFirstLaunch) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: ResponsiveCenter(
                  // مفيش const عن قصد، عشان الـ widgets تتبني مع تغيير اللغة
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      AppBrandHeader(),
                      const Spacer(),
                      _TitleSection(),
                      const SizedBox(height: 32),
                      _LanguageList(),
                      const Spacer(),
                      const SizedBox(height: 24),
                      _ContinueButton(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TitleSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          LocaleKeys.chooseLanguage.tr(),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          LocaleKeys.chooseLanguageSubtitle
              .tr(namedArgs: {'app': LocaleKeys.appName.tr()}),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LanguageList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      buildWhen: (p, c) => p.selectedCode != c.selectedCode,
      builder: (context, state) {
        return Column(
          children: [
            for (final language in AppLanguages.supported) ...[
              LanguageOptionTile(
                language: language,
                isSelected: state.selectedCode == language.code,
                onTap: () {
                  context.read<LanguageCubit>().select(language.code);
                  // تغيير فوري للنص والاتجاه
                  context.setLocale(language.locale);
                },
              ),
              if (language != AppLanguages.supported.last)
                const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _ContinueButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        final isSaving = state.status == LanguageStatus.saving;

        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed:
            isSaving ? null : () => context.read<LanguageCubit>().save(),
            child: isSaving
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(LocaleKeys.continueBtn.tr(context: context)),
          ),
        );
      },
    );
  }
}