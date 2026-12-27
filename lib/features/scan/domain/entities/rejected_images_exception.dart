
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';

class RejectedImagesException extends AppException {
  const RejectedImagesException(this.pages) : super(LocaleKeys.errRejected);

  /// أرقام الصور المرفوضة، بتبدأ من 1
  final List<int> pages;
}