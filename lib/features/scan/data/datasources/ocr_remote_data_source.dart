import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

/// العقد اللي الباك اند هيتربط بيه (رفع الملفات + نسبة التقدم + النتيجة).
abstract class OcrRemoteDataSource {
  Stream<OcrProgress> process(List<ScanFile> files);
}
