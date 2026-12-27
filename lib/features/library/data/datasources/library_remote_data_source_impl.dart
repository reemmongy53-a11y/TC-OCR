// lib/features/library/data/datasources/library_remote_data_source_impl.dart
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/library/data/datasources/library_remote_data_source.dart';
import 'package:scan_project/features/library/data/models/document_model.dart';
import 'package:scan_project/features/library/data/models/folder_model.dart';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';
import 'package:scan_project/features/scan/data/models/ocr_result_parser.dart';
import 'package:scan_project/features/scan/data/models/signature_loader.dart';

class LibraryRemoteDataSourceImpl implements LibraryRemoteDataSource {
  LibraryRemoteDataSourceImpl(this.dio);

  final Dio dio;

  /// الأسطر اللي اتضافت من التطبيق: "documentId|id" -> رقم الـ block.
  /// عشان Retry يعدّل نفس السطر بدل ما يضيف واحد تاني.
  final Map<String, int> _addedBlocks = {};

  @override
  Future<List<DocumentEntity>> getDocuments({
    String query = '',
    DateTime? from,
    DateTime? to,
    String? folderId,
  }) =>
      _run(() => _getAll('documents/', DocumentModel.fromJson, {
        // المستندات اللي لسه بتتراجع ما تظهرش.
        'status': 'saved',
        'ordering': '-created_at',
        if (query.trim().isNotEmpty) 'q': query.trim(),
        if (folderId != null) 'folder': folderId,
        if (from != null) 'created_from': _day(from),
        // عندنا to غير شامل، والسيرفر created_to شامل.
        if (to != null)
          'created_to': _day(DateTime(to.year, to.month, to.day - 1)),
      }));
  @override
  Future<void> deleteDocument(String documentId) =>
      _run(() => dio.delete<void>('documents/$documentId/'));

  @override
  Future<void> deleteFolder(String folderId) =>
      _run(() => dio.delete<void>('folders/$folderId/'));

  @override
  Future<List<FolderEntity>> getFolders() =>
      _run(() => _getAll('folders/', FolderModel.fromJson, {}));

  @override
  Future<FolderEntity> createFolder(String name) => _run(
        () async {
      final response = await dio.post<Map<String, dynamic>>(
        'folders/',
        data: {'name': name.trim()},
      );
      return FolderModel.fromJson(response.data!);
    },
    // افتراض: 400 هنا معناه إن الاسم مكرر.
    on400: LocaleKeys.errFolderExists,
  );

  /// [text] مش بيتبعت: السيرفر عنده النص، وإحنا بنبعت [corrections] بس.
  @override
  Future<DocumentEntity> saveDocument({
    required String documentId,
    required String name,
    String? folderId,
    required String text,
    Map<String, String?> corrections = const {},
  }) =>
      _run(
            () async {
          for (final entry in corrections.entries) {
            await _sendCorrection(documentId, entry.key, entry.value);
          }
          final updated = await dio.patch<Map<String, dynamic>>(
            'documents/$documentId/',
            data: {'title': name.trim(), 'folder': folderId},
          );
          await dio.post<dynamic>(
            'documents/$documentId/save/',
            data: {'acknowledge_warnings': false},
          );
          return DocumentModel.fromJson(updated.data!);
        },
        onNetwork: LocaleKeys.errSaveConnection,
      );

  @override
  Future<DocumentContent> getDocumentContent(String documentId) =>
      _run(() async {
        final review = await dio
            .get<Map<String, dynamic>>('documents/$documentId/review/');
        final tables =
        await dio.get<List<dynamic>>('documents/$documentId/tables/');
        final result = OcrResultParser.parse(
          documentId,
          review.data!,
          tables.data ?? [],
        );
        final numbers = [
          for (final page in review.data!['pages'] as List<dynamic>)
            (page as Map<String, dynamic>)['number'] as int,
        ];

        return DocumentContent(
          pages: await attachSignatures(
            dio,
            documentId,
            // المستند محفوظ، فمفيش تظليل للمراجعة.
            [
              for (final page in result.pages)
                page.mapSegments((s) => s.copyWith(reviewed: true)),
            ],
            numbers,
          ),
          pageNumbers: numbers,
        );
      });

  @override
  Future<Uint8List?> getPageImage(String documentId, int page) =>
      _run(() async {
        final response = await dio.get<List<int>>(
          'documents/$documentId/pages/$page/image/',
          options: Options(responseType: ResponseType.bytes),
        );
        final bytes = response.data;
        return bytes == null ? null : Uint8List.fromList(bytes);
      });

  @override
  Future<ExportFile> exportDocument(
      String documentId,
      ExportFormat format,
      String fileName,
      ) =>
      _run(() async {
        final response = await dio.get<List<int>>(
          'documents/$documentId/export/${format.apiName}/',
          queryParameters: {'name': fileName},
          options: Options(
            responseType: ResponseType.bytes,
            receiveTimeout: const Duration(minutes: 2),
          ),
        );
        final extension = format == ExportFormat.original
            ? _originalExtension(response.headers)
            : format.apiName;

        return ExportFile(
          name: '$fileName.$extension',
          bytes: Uint8List.fromList(response.data!),
        );
      });

  /// الملفات الأصلية ممكن تكون PDF أو صورة، فبنعرف من رد السيرفر.
  String _originalExtension(Headers headers) {
    final type = headers.value(Headers.contentTypeHeader) ?? '';
    if (type.contains('pdf')) return 'pdf';
    if (type.contains('zip')) return 'zip';
    if (type.contains('png')) return 'png';
    if (type.contains('jpeg')) return 'jpg';

    final disposition = headers.value('content-disposition') ?? '';
    final match = RegExp(r'\.([A-Za-z0-9]{2,5})"?$').firstMatch(disposition);
    return match?.group(1) ?? 'bin';
  }

  @override
  Future<DocumentEntity> updateDocument({
    required DocumentEntity document,
    required String name,
    String? folderId,
    Map<String, String?> corrections = const {},
  }) =>
      _run(
            () async {
          for (final entry in corrections.entries) {
            await _sendCorrection(document.id, entry.key, entry.value);
          }
          // المستند محفوظ أصلاً، فمش بننادي save/ تاني.
          final response = await dio.patch<Map<String, dynamic>>(
            'documents/${document.id}/',
            data: {'title': name.trim(), 'folder': folderId},
          );
          return DocumentModel.fromJson(response.data!);
        },
        onNetwork: LocaleKeys.errSaveConnection,
      );

  @override
  Future<Uint8List?> getTextCrop(String documentId, int page, int block) =>
      _run(() async {
        final response = await dio.get<List<int>>(
          'documents/$documentId/pages/$page/blocks/$block/crop/',
          options: Options(responseType: ResponseType.bytes),
        );
        final bytes = response.data;
        return bytes == null ? null : Uint8List.fromList(bytes);
      });

  /// [id] شكله "صفحة:block,block" أو "add:صفحة:box" (خلية فاضية)
  /// أو "new:صفحة:رقم" (سطر جديد). و[text] = null يعني تأكيد من غير تغيير.
  Future<void> _sendCorrection(
      String documentId,
      String id,
      String? text,
      ) async {
    if (id.startsWith('empty:')) return;
    if (id.startsWith('add:') || id.startsWith('new:')) {
      await _addBlock(documentId, id, text?.trim() ?? '');
      return;
    }

    final [page, indices] = id.split(':');

    for (final (i, index) in indices.split(',').indexed) {
      await dio.patch<dynamic>(
        'documents/$documentId/pages/$page/blocks/$index/',
        data: {
          // خلية فيها أكتر من block: النص كله في الأول والباقي يفضى.
          if (text != null) 'text': i == 0 ? text : '',
          'confirm': true,
        },
      );
    }
  }

  Future<void> _addBlock(String documentId, String id, String text) async {
    if (text.isEmpty) return;

    final [kind, page, extra] = id.split(':');
    final key = '$documentId|$id';
    final index = _addedBlocks[key];

    if (index == null) {
      final response = await dio.post<Map<String, dynamic>>(
        'documents/$documentId/pages/$page/blocks/',
        data: {
          'text': text,
          // الـ box للخلية بس، السطر الجديد بينزل في آخر الصفحة
          if (kind == 'add') 'box': extra.split(',').map(num.parse).toList(),
        },
      );
      _addedBlocks[key] = response.data!['index'] as int;
    } else {
      await dio.patch<dynamic>(
        'documents/$documentId/pages/$page/blocks/$index/',
        data: {'text': text, 'confirm': true},
      );
    }
  }

  /// الشاشات لسه من غير pagination، فبنجيب كل الصفحات.
  Future<List<T>> _getAll<T>(
      String path,
      T Function(Map<String, dynamic>) fromJson,
      Map<String, dynamic> query,
      ) async {
    final items = <T>[];
    var page = 1;
    while (true) {
      final response = await dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...query, 'page': page},
      );
      final results = response.data!['results'] as List<dynamic>;
      items.addAll(results.map((e) => fromJson(e as Map<String, dynamic>)));
      if (response.data!['next'] == null) return items;
      page++;
    }
  }

  String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';

  Future<T> _run<T>(
      Future<T> Function() action, {
        String? on400,
        String? onNetwork,
      }) async {
    try {
      return await action();
    } on DioException catch (e) {
      final key = switch (e.response?.statusCode) {
        null => onNetwork ?? LocaleKeys.errNetwork,
        400 => on400,
        _ => null,
      };
      throw AppException(key ?? LocaleKeys.errUnknown);
    }
  }
}