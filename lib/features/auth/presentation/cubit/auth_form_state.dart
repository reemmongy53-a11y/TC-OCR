import 'package:scan_project/core/utils/form_status.dart';

/// حالة بسيطة لأي فورم (login / sign up / ...)
class AuthFormState {
  final FormStatus status;
  final String? errorKey;

  const AuthFormState({this.status = FormStatus.initial, this.errorKey});
}
