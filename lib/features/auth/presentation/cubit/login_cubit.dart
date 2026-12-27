
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/utils/form_status.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/cubit/auth_form_state.dart';

class LoginCubit extends Cubit<AuthFormState> {
  LoginCubit(this._repository) : super(const AuthFormState());

  final AuthRepository _repository;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (state.status == FormStatus.loading) return;
    emit(const AuthFormState(status: FormStatus.loading));

    try {
      await _repository.login(username: username.trim(), password: password);
      if (isClosed) return;
      emit(const AuthFormState(status: FormStatus.success));
    } on AppException catch (e) {
      if (isClosed) return;
      emit(AuthFormState(status: FormStatus.failure, errorKey: e.messageKey));
    }
  }
}