import 'package:scan_project/core/utils/form_status.dart';

class OtpState {
  final FormStatus status;
  final String? errorKey;

  /// ثواني الانتظار قبل ما زرار إعادة الإرسال يشتغل
  final int resendSeconds;

  /// بيتملي بس في مسار إعادة تعيين الباسورد
  final String? resetToken;

  const OtpState({
    this.status = FormStatus.initial,
    this.errorKey,
    this.resendSeconds = 0,
    this.resetToken,
  });

  /// ملحوظة: errorKey بيتمسح مع كل copyWith. ده مقصود، لأن الخطأ بيتعرض مرة واحدة (SnackBar).
  OtpState copyWith({
    FormStatus? status,
    String? errorKey,
    int? resendSeconds,
    String? resetToken,
  }) {
    return OtpState(
      status: status ?? this.status,
      errorKey: errorKey,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      resetToken: resetToken ?? this.resetToken,
    );
  }
}
