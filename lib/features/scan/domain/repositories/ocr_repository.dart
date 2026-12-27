import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

abstract class OcrRepository {
  /// بيرجّع Stream: كل عنصر فيه نسبة التقدم، وآخر عنصر فيه النتيجة.
  /// لو حصل خطأ الـ Stream بيرمي Error. وإلغاء الاشتراك = إلغاء العملية.
  Stream<OcrProgress> processDocuments(List<ScanFile> files);
}
