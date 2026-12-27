import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/data/datasources/ocr_remote_data_source.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

/// معالجة وهمية لحد ما الباك اند يتوصل.
/// failFirstAttempt: أول محاولة بتفشل عشان تختبري شاشة الخطأ والـ Retry.
class FakeOcrRemoteDataSource implements OcrRemoteDataSource {
  FakeOcrRemoteDataSource({this.failFirstAttempt = true});

  final bool failFirstAttempt;
  int _attempts = 0;

  @override
  Stream<OcrProgress> process(List<ScanFile> files) async* {
    _attempts++;
    final shouldFail = failFirstAttempt && _attempts == 1;

    const steps = 20;
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));

      if (shouldFail && i == 12) {
        throw const AppException(LocaleKeys.errUnknown);
      }

      if (i == steps) {
        yield OcrProgress(value: 1, result: _sampleResult(files.length));
      } else {
        yield OcrProgress(value: i / steps);
      }
    }
  }

  /// صفحة لكل ملف. الصفحة الأولى فيها جملتين ثقتهم قليلة.
  OcrResult _sampleResult(int fileCount) {
    final count = fileCount < 1 ? 1 : fileCount;
    return OcrResult(
      documentId: 'fake-doc-1',
      suggestedName: 'QA-2026-418 Quality Report',
      pages: [for (var i = 0; i < count; i++) _samplePage(i)],
    );
  }

  OcrPage _samplePage(int page) {
    final p = 'p$page';
    final lowConfidence = page == 0;

    OcrSegment seg(
        String id,
        String text, {
          double confidence = 0.97,
          NormalizedBox? box,
        }) {
      return OcrSegment(
        id: '$p-$id',
        text: text,
        confidence: confidence,
        box: box,
      );
    }

    return OcrPage(
      blocks: [
        OcrParagraph(
          segments: [seg('h1', 'Quality & Lab Inspection Report')],
          isHeading: true,
        ),
        OcrParagraph(
          segments: [
            seg('a', 'Lot inspection completed at Bursa Dokuma Tesisi.'),
            seg(
              'flag-1',
              'Fabric weight measured at 385 g/m² with dimensional stability within corporate tolerance.',
              confidence: lowConfidence ? 0.62 : 0.97,
              box: const NormalizedBox(0.12, 0.36, 0.88, 0.43),
            ),
          ],
        ),
        OcrParagraph(
          segments: [seg('h2', 'ملخص الفحص والمطابقة')],
          isRtl: true,
          isHeading: true,
        ),
        OcrParagraph(
          segments: [
            seg('c', 'تمت مراجعة عينات النسيج والمطابقة الفنية في قسم الجودة.'),
            seg(
              'flag-2',
              'بتاريخ ١٢ ديسمبر ٢٠٢٦ مع اختبار المواصفات الفنية.',
              confidence: lowConfidence ? 0.71 : 0.96,
              box: const NormalizedBox(0.15, 0.50, 0.85, 0.56),
            ),
          ],
          isRtl: true,
        ),
        OcrTable(
          rows: [
            [
              seg('t0-0', 'Parameter'),
              seg('t0-1', 'Result'),
              seg('t0-2', 'Status'),
            ],
            [
              seg('t1-0', 'Tensile Strength'),
              seg('t1-1', '420 N'),
              seg('t1-2', 'Pass'),
            ],
          ],
        ),
      ],
    );
  }
}