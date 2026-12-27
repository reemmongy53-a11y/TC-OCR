import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/core/utils/validators.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';

import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/auth_form_state.dart';
import 'package:scan_project/features/auth/presentation/cubit/login_cubit.dart';
import 'package:scan_project/features/auth/presentation/view/forgot_password_screen.dart';
import 'package:scan_project/features/auth/presentation/view/sign_up_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';
import 'package:scan_project/features/shell/presentation/main_shell.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(
        context.read<AuthRepository>(),
      ),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();

  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    context.read<LoginCubit>().login(
      username: _username.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appName = LocaleKeys.appName.tr();

    return BlocListener<LoginCubit, AuthFormState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const MainShell(),
            ),
                (_) => false,
          );
        } else if (state.status == FormStatus.failure) {
          showAuthError(context, state.errorKey);
        }
      },
      child: AuthScaffold(
        bottom: AuthFooterLink(
          prompt: LocaleKeys.newToApp.tr(
            namedArgs: {'app': appName},
          ),
          action: LocaleKeys.signUp.tr(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const SignUpScreen(),
            ),
          ),
        ),
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTitle(
                  title: LocaleKeys.loginTitle.tr(),
                  subtitle: LocaleKeys.loginSubtitle.tr(
                    namedArgs: {'app': appName},
                  ),
                ),

                const SizedBox(height: 28),

                AppTextField(
                  label: LocaleKeys.fieldUsername.tr(),
                  hint: LocaleKeys.hintUsername.tr(),
                  controller: _username,
                  prefixIcon: Icons.person_outline,
                  autofillHints: const [
                    AutofillHints.username,
                  ],
                  validator: Validators.notEmpty,
                ),

                const SizedBox(height: 16),

                AppTextField(
                  label: LocaleKeys.fieldPassword.tr(),
                  controller: _password,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [
                    AutofillHints.password,
                  ],
                  validator: Validators.notEmpty,
                  onSubmitted: (_) => _submit(),
                ),

                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordScreen(),
                      ),
                    ),
                    child: Text(
                      LocaleKeys.forgotPasswordLink.tr(),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                BlocBuilder<LoginCubit, AuthFormState>(
                  buildWhen: (prev, curr) =>
                  prev.status != curr.status,
                  builder: (context, state) {
                    return AuthSubmitButton(
                      label: LocaleKeys.login.tr(),
                      isLoading: state.status == FormStatus.loading,
                      onPressed: _submit,
                    );
                  },
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
