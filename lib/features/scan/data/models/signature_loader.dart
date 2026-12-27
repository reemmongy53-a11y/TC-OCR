import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';

/// بيجيب صور التوقيعات ويحط كل واحدة في صفحتها.
/// [numbers]: أرقام الصفحات بنفس ترتيب [pages].
Future<List<OcrPage>> attachSignatures(
    Dio dio,
    String documentId,
    List<OcrPage> pages,
    List<int> numbers,
    ) async {
  final images = <int, List<Uint8List>>{};

  try {
    final list =
    await dio.get<List<dynamic>>('documents/$documentId/signatures/');

    for (final item in (list.data ?? []).cast<Map<String, dynamic>>()) {
      final image = await dio.get<List<int>>(
        'documents/$documentId/signatures/${item['id']}/image/',
        options: Options(responseType: ResponseType.bytes),
      );
      (images[item['page'] as int] ??= [])
          .add(Uint8List.fromList(image.data!));
    }
  } on DioException {
    // التوقيع إضافة: لو فشل تحميله، المستند يفتح عادي من غيره.
  }

  return [
    for (final (i, page) in pages.indexed)
      page.withSignatures(images[numbers[i]] ?? const []),
  ];
}
