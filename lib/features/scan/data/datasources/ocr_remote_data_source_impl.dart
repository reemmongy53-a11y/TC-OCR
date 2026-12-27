import 'package:dio/dio.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/data/datasources/ocr_remote_data_source.dart';
import 'package:scan_project/features/scan/data/models/ocr_result_parser.dart';
import 'package:scan_project/features/scan/data/models/signature_loader.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/rejected_images_exception.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

class OcrRemoteDataSourceImpl implements OcrRemoteDataSource {
  OcrRemoteDataSourceImpl(this.dio);

  final Dio dio;

  static const _pollEvery = Duration(seconds: 2);

  @override
  Stream<OcrProgress> process(List<ScanFile> files) async* {
    String? id;
    var finished = false;

    try {
      yield const OcrProgress(value: 0);
      id = await _upload(files);
      yield const OcrProgress(value: 0.2);

      var failures = 0;
      while (true) {
        await Future<void>.delayed(_pollEvery);

        Map<String, dynamic> doc;
        try {
          doc = await _get('documents/$id/');
          failures = 0;
        } on DioException {
          // انقطاع لحظي مايفشلش العملية.
          if (++failures >= 3) rethrow;
          continue;
        }

        final status = doc['status'];
        if (status == 'needs_review' || status == 'saved') break;
        if (status == 'rejected') {
          // السيرفر خلص خلاص، فمفيش حاجة نلغيها.
          finished = true;
          var pages =
          (doc['rejected_pages'] as List<dynamic>? ?? []).cast<int>();

          // لو الأرقام مش هنا، ناخدها من quality_rejected في review
          if (pages.isEmpty) {
            try {
              final review = await _get('documents/$id/review/');
              pages = [
                for (final page in review['pages'] as List<dynamic>)
                  if ((page as Map<String, dynamic>)['quality_rejected'] == true)
                    page['number'] as int,
              ];
            } on DioException {
              // هتظهر رسالة الرفض العامة من غير أرقام
            }
          }
          throw RejectedImagesException(pages);
        }
        if (status != 'queued' && status != 'processing') {
          finished = true;
          throw const AppException(LocaleKeys.errUnknown);
        }

        // السيرفر progress من 0 لـ 100. الـ yield هو اللي بيخلي الإلغاء يشتغل.
        final progress = (doc['progress'] as num? ?? 0) / 100;
        yield OcrProgress(value: 0.2 + progress.clamp(0, 1) * 0.75);
      }

      final review = await _get('documents/$id/review/');
      final tables = await dio.get<List<dynamic>>('documents/$id/tables/');
      final parsed = OcrResultParser.parse(id, review, tables.data ?? []);
      final pages = await attachSignatures(
        dio,
        id,
        parsed.pages,
        [
          for (final page in review['pages'] as List<dynamic>)
            (page as Map<String, dynamic>)['number'] as int,
        ],
      );
      finished = true;

      yield OcrProgress(
        value: 1,
        result: OcrResult(
          documentId: parsed.documentId,
          suggestedName: parsed.suggestedName,
          pages: pages,
        ),
      );
    } on AppException {
      rethrow;
    } on DioException catch (e) {
      throw AppException(
        e.response == null ? LocaleKeys.errNetwork : LocaleKeys.errUnknown,
      );
    } catch (_) {
      throw const AppException(LocaleKeys.errUnknown);
    } finally {
      // المستخدم ألغى أو الاتصال وقع: نوقف المعالجة على السيرفر.
      if (id != null && !finished) {
        try {
          await dio.post<dynamic>('documents/$id/cancel/');
        } catch (_) {}
      }
    }
  }

  Future<String> _upload(List<ScanFile> files) async {
    final form = FormData();
    // من غير فاتورة: الشاشات لسه مافيهاش تأكيد حقول الفواتير.
    form.fields.add(const MapEntry('kind', 'general'));
    for (final file in files) {
      // المفتاح لازم 'files' بالظبط (من غير []).
      form.files.add(MapEntry(
        'files',
        MultipartFile.fromBytes(file.bytes, filename: file.name),
      ));
    }

    final response = await dio.post<Map<String, dynamic>>(
      'documents/',
      data: form,
      options: Options(
        sendTimeout: const Duration(minutes: 3),
        receiveTimeout: const Duration(minutes: 1),
      ),
    );
    return response.data!['id'] as String;
  }

  Future<Map<String, dynamic>> _get(String path) async =>
      (await dio.get<Map<String, dynamic>>(path)).data!;
}