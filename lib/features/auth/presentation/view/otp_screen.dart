import 'package:easy_localization/easy_localization.dart' hide TextDirection;import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/core/widgets/otp_field.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:scan_project/features/auth/presentation/cubit/otp_state.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

/// بيتنادى لما الكود يتأكد. resetToken بيبقى null في تأكيد الإيميل.
typedef OtpVerifiedCallback = void Function(
    BuildContext context,
    String? resetToken,
    );

/// شاشة واحدة للحالتين: تأكيد الإيميل بعد التسجيل، وكود إعادة تعيين الباسورد.
class OtpScreen extends StatelessWidget {
  const OtpScreen({
    super.key,
    required this.email,
    required this.purpose,
    required this.onVerified,
  });

  final String email;
  final OtpPurpose purpose;
  final OtpVerifiedCallback onVerified;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OtpCubit(
        context.read<AuthRepository>(),
        email: email,
        purpose: purpose,
      ),
      child: _OtpView(email: email, purpose: purpose, onVerified: onVerified),
    );
  }
}

class _OtpView extends StatefulWidget {
  const _OtpView({
    required this.email,
    required this.purpose,
    required this.onVerified,
  });

  final String email;
  final OtpPurpose purpose;
  final OtpVerifiedCallback onVerified;

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  static const int _codeLength = 6;

  final _code = TextEditingController();

  bool get _isReset => widget.purpose == OtpPurpose.passwordReset;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (_code.text.length != _codeLength) {
      showAuthError(context, LocaleKeys.errOtpIncomplete);
      return;
    }
    context.read<OtpCubit>().verify(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocListener<OtpCubit, OtpState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          widget.onVerified(context, state.resetToken);
        } else if (state.status == FormStatus.failure) {
          showAuthError(context, state.errorKey);
          _code.clear();
        }
      },
      child: AuthScaffold(
        showBack: true,
        centerContent: true,
        bottom: BlocBuilder<OtpCubit, OtpState>(
          buildWhen: (prev, curr) => prev.status != curr.status,
          builder: (context, state) => AuthSubmitButton(
            label: (_isReset ? LocaleKeys.verifyCode : LocaleKeys.verify).tr(),
            isLoading: state.status == FormStatus.loading,
            onPressed: _submit,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primaryContainer,
              ),
              child: Icon(
                Icons.mail_outline,
                size: 28,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            AuthTitle(
              centered: true,
              title: (_isReset
                  ? LocaleKeys.checkEmailTitle
                  : LocaleKeys.verifyEmailTitle)
                  .tr(),
              subtitle: (_isReset
                  ? LocaleKeys.checkEmailSubtitle
                  : LocaleKeys.verifyEmailSubtitle)
                  .tr(),
            ),
            const SizedBox(height: 4),
            Text(
              widget.email,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 28),
            OtpField(
              controller: _code,
              length: _codeLength,
              onCompleted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (prev, curr) => prev.resendSeconds != curr.resendSeconds,
              builder: (context, state) {
                if (state.resendSeconds > 0) {
                  return Text(
                    LocaleKeys.resendCodeIn.tr(
                      namedArgs: {'seconds': '${state.resendSeconds}'},
                    ),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  );
                }
                return TextButton(
                  onPressed: () {
                    _code.clear();
                    context.read<OtpCubit>().resend();
                  },
                  child: Text(LocaleKeys.resendCode.tr()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
