/// أي خطأ متوقع (من الباك اند أو من الـ validation) بيتحول لـ AppException.
/// بنخزن مفتاح الترجمة مش النص، فالرسالة بتظهر باللغة الحالية.
class AppException implements Exception {
  const AppException(this.messageKey);

  final String messageKey;
}
