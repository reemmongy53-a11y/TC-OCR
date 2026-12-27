
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';

/// نتيجة المعالجة: صفحات فيها النص المستخرج
class OcrResult {
  const OcrResult({
    required this.documentId,
    required this.suggestedName,
    required this.pages,
  });

  /// معرّف المستند على السيرفر (الصور اترفعت وقت المعالجة)
  final String documentId;
  final String suggestedName;
  final List<OcrPage> pages;
}

class OcrProgress {
  const OcrProgress({required this.value, this.result});

  /// من 0.0 لـ 1.0
  final double value;

  /// بتتملي في آخر عنصر بس
  final OcrResult? result;
}