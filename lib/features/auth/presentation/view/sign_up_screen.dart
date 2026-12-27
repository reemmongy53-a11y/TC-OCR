import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/core/utils/validators.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/auth_form_state.dart';
import 'package:scan_project/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:scan_project/features/auth/presentation/view/otp_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

import 'package:scan_project/features/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:scan_project/features/shell/presentation/main_shell.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignUpCubit(context.read<AuthRepository>()),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _username.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<SignUpCubit>().signUp(
      fullName: _fullName.text,
      email: _email.text,
      username: _username.text,
      password: _password.text,
    );
  }

  void _goToOtp() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          email: _email.text.trim(),
          purpose: OtpPurpose.emailVerification,
          onVerified: (context, _) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainShell()),
                  (_) => false,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignUpCubit, AuthFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          _goToOtp();
        } else if (state.status == FormStatus.failure) {
          showAuthError(context, state.errorKey);
        }
      },
      child: AuthScaffold(
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<SignUpCubit, AuthFormState>(
              buildWhen: (prev, curr) => prev.status != curr.status,
              builder: (context, state) => AuthSubmitButton(
                label: LocaleKeys.signUp.tr(),
                isLoading: state.status == FormStatus.loading,
                onPressed: _submit,
              ),
            ),
            const SizedBox(height: 12),
            AuthFooterLink(
              prompt: LocaleKeys.alreadyHaveAccount.tr(),
              action: LocaleKeys.login.tr(),
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTitle(
                  title: LocaleKeys.signUpTitle.tr(),
                  subtitle: LocaleKeys.signUpSubtitle.tr(),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: LocaleKeys.fieldFullName.tr(),
                  hint: LocaleKeys.hintFullName.tr(),
                  controller: _fullName,
                  prefixIcon: Icons.person_outline,
                  keyboardType: TextInputType.name,
                  autofillHints: const [AutofillHints.name],
                  validator: Validators.notEmpty,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: LocaleKeys.fieldEmail.tr(),
                  hint: LocaleKeys.hintEmail.tr(),
                  controller: _email,
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: LocaleKeys.fieldUsername.tr(),
                  hint: LocaleKeys.hintUsername.tr(),
                  controller: _username,
                  prefixIcon: Icons.badge_outlined,
                  autofillHints: const [AutofillHints.newUsername],
                  validator: Validators.username,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: LocaleKeys.fieldPassword.tr(),
                  hint: LocaleKeys.hintPassword.tr(),
                  controller: _password,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: LocaleKeys.fieldConfirmPassword.tr(),
                  hint: LocaleKeys.hintConfirmPassword.tr(),
                  controller: _confirmPassword,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.confirmPassword(_password),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
