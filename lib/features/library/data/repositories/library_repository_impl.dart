import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'dart:typed_data';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'dart:async';

import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/library/data/datasources/library_remote_data_source.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl(this._remote);

  final LibraryRemoteDataSource _remote;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// أي خطأ مش متوقع بيتحول لـ AppException
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(LocaleKeys.errUnknown);
    }

  }
  @override
  Future<void> deleteDocument(String documentId) => _guard(() async {
    await _remote.deleteDocument(documentId);
    _changes.add(null);
  });

  @override
  Future<void> deleteFolder(String folderId) => _guard(() async {
    await _remote.deleteFolder(folderId);
    _changes.add(null);
  });

  @override
  Future<List<DocumentEntity>> getDocuments({
    String query = '',
    DateTime? from,
    DateTime? to,
    String? folderId,
  }) =>
      _guard(
            () => _remote.getDocuments(
          query: query,
          from: from,
          to: to,
          folderId: folderId,
        ),
      );

  @override
  Future<List<FolderEntity>> getFolders() => _guard(_remote.getFolders);

  @override
  Future<FolderEntity> createFolder(String name) =>
      _guard(() => _remote.createFolder(name));

  @override
  Future<DocumentEntity> saveDocument({
    required String documentId,
    required String name,
    String? folderId,
    required String text,
    Map<String, String?> corrections = const {},
  }) =>
      _guard(() async {
        final document = await _remote.saveDocument(
          documentId: documentId,
          name: name,
          folderId: folderId,
          text: text,
          corrections: corrections,
        );
        // بنبلّغ القوائم (History والمجلدات) إن فيه مستند جديد
        _changes.add(null);
        return document;
      });

  @override
  Future<DocumentContent> getDocumentContent(String documentId) =>
      _guard(() => _remote.getDocumentContent(documentId));

  @override
  Future<Uint8List?> getPageImage(String documentId, int page) =>
      _guard(() => _remote.getPageImage(documentId, page));


  @override
  Future<ExportFile> exportDocument(
      String documentId,
      ExportFormat format,
      String fileName,
      ) =>
      _guard(() => _remote.exportDocument(documentId, format, fileName));

  @override
  Future<DocumentEntity> updateDocument({
    required DocumentEntity document,
    required String name,
    String? folderId,
    Map<String, String?> corrections = const {},
  }) =>
      _guard(() async {
        final updated = await _remote.updateDocument(
          document: document,
          name: name,
          folderId: folderId,
          corrections: corrections,
        );
        _changes.add(null);
        return updated;
      });

  @override
  Future<Uint8List?> getTextCrop(String documentId, int page, int block) =>
      _guard(() => _remote.getTextCrop(documentId, page, block));

}
