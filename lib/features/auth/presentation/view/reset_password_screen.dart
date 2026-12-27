import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/core/utils/validators.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/auth_form_state.dart';
import 'package:scan_project/features/auth/presentation/cubit/reset_password_cubit.dart';
import 'package:scan_project/features/auth/presentation/view/reset_success_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, required this.token});

  /// التوكن المؤقت اللي رجع من التحقق من الكود
  final String token;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResetPasswordCubit(context.read<AuthRepository>()),
      child: _ResetPasswordView(token: token),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView({required this.token});

  final String token;

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ResetPasswordCubit>().resetPassword(
      token: widget.token,
      newPassword: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appName = LocaleKeys.appName.tr();

    return BlocListener<ResetPasswordCubit, AuthFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const ResetSuccessScreen()),
                (_) => false,
          );
        } else if (state.status == FormStatus.failure) {
          showAuthError(context, state.errorKey);
        }
      },
      child: AuthScaffold(
        showBack: true,
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTitle(
                  title: LocaleKeys.newPasswordTitle.tr(),
                  subtitle: LocaleKeys.newPasswordSubtitle
                      .tr(namedArgs: {'app': appName}),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: LocaleKeys.fieldNewPassword.tr(),
                  controller: _password,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.strongPassword,
                ),
                const SizedBox(height: 6),
                Text(
                  LocaleKeys.passwordRules.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: LocaleKeys.fieldConfirmPassword.tr(),
                  controller: _confirmPassword,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.confirmPassword(_password),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                BlocBuilder<ResetPasswordCubit, AuthFormState>(
                  buildWhen: (prev, curr) => prev.status != curr.status,
                  builder: (context, state) => AuthSubmitButton(
                    label: LocaleKeys.resetPassword.tr(),
                    isLoading: state.status == FormStatus.loading,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
