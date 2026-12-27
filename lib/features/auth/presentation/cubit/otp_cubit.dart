import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/otp_state.dart';

enum OtpPurpose { emailVerification, passwordReset }

const int _resendCooldown = 30;

class OtpCubit extends Cubit<OtpState> {
  OtpCubit(
      this._repository, {
        required this.email,
        required this.purpose,
      }) : super(const OtpState(resendSeconds: _resendCooldown)) {
    _startTimer();
  }

  final AuthRepository _repository;
  final String email;
  final OtpPurpose purpose;

  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendSeconds - 1;
      if (left <= 0) timer.cancel();
      emit(state.copyWith(resendSeconds: left < 0 ? 0 : left));
    });
  }

  Future<void> verify(String code) async {
    if (state.status == FormStatus.loading) return;
    emit(state.copyWith(status: FormStatus.loading));

    try {
      String? token;
      switch (purpose) {
        case OtpPurpose.emailVerification:
          await _repository.verifyEmailOtp(email: email, code: code);
        case OtpPurpose.passwordReset:
          token = await _repository.verifyResetCode(email: email, code: code);
      }
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.success, resetToken: token));
    } on AppException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.failure, errorKey: e.messageKey));
    }
  }

  Future<void> resend() async {
    if (state.resendSeconds > 0) return;

    // بنرجّع الحالة initial عشان لو الإرسال فشل تاني الرسالة تظهر تاني.
    emit(state.copyWith(status: FormStatus.initial));

    try {
      switch (purpose) {
        case OtpPurpose.emailVerification:
          await _repository.resendOtp(email: email);
        case OtpPurpose.passwordReset:
          await _repository.sendResetCode(email: email);
      }
      if (isClosed) return;
      emit(state.copyWith(resendSeconds: _resendCooldown));
      _startTimer();
    } on AppException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(status: FormStatus.failure, errorKey: e.messageKey));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
