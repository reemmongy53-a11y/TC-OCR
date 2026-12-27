import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/core/utils/validators.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/auth_form_state.dart';
import 'package:scan_project/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:scan_project/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:scan_project/features/auth/presentation/view/otp_screen.dart';
import 'package:scan_project/features/auth/presentation/view/reset_password_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotPasswordCubit(context.read<AuthRepository>()),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ForgotPasswordCubit>().sendCode(_email.text);
  }

  void _goToOtp() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          email: _email.text.trim(),
          purpose: OtpPurpose.passwordReset,
          onVerified: (context, resetToken) {
            // pushReplacement: زرار الرجوع من شاشة الباسورد يرجّع لشاشة الإيميل مش للكود
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ResetPasswordScreen(token: resetToken ?? ''),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appName = LocaleKeys.appName.tr();
    final scheme = Theme.of(context).colorScheme;

    return BlocListener<ForgotPasswordCubit, AuthFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          _goToOtp();
        } else if (state.status == FormStatus.failure) {
          showAuthError(context, state.errorKey);
        }
      },
      child: AuthScaffold(
        showBack: true,
        bottom: AuthFooterLink(
          prompt: LocaleKeys.rememberPassword.tr(),
          action: LocaleKeys.backToLogin.tr(),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primaryContainer,
                ),
                child: Icon(
                  Icons.lock_reset,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              AuthTitle(
                title: LocaleKeys.forgotTitle.tr(),
                subtitle:
                LocaleKeys.forgotSubtitle.tr(namedArgs: {'app': appName}),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: LocaleKeys.fieldEmailAddress.tr(),
                hint: LocaleKeys.hintEmail.tr(),
                controller: _email,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              BlocBuilder<ForgotPasswordCubit, AuthFormState>(
                buildWhen: (prev, curr) => prev.status != curr.status,
                builder: (context, state) => AuthSubmitButton(
                  label: LocaleKeys.sendCode.tr(),
                  isLoading: state.status == FormStatus.loading,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
