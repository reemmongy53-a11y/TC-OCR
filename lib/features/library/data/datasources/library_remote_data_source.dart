import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'dart:typed_data';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';

/// العقد اللي الباك اند هيتربط بيه.
abstract class LibraryRemoteDataSource {
  Future<List<DocumentEntity>> getDocuments({
    String query = '',
    DateTime? from,
    DateTime? to,
    String? folderId,
  });

  Future<List<FolderEntity>> getFolders();

  Future<FolderEntity> createFolder(String name);

  Future<DocumentEntity> saveDocument({
    required String documentId,
    required String name,
    String? folderId,
    required String text,
    Map<String, String?> corrections = const {},
  });

  Future<DocumentContent> getDocumentContent(String documentId);

  /// صورة صفحة، أو null لو مفيش.
  Future<Uint8List?> getPageImage(String documentId, int page);


  Future<ExportFile> exportDocument(
      String documentId,
      ExportFormat format,
      String fileName,
      );

  Future<DocumentEntity> updateDocument({
    required DocumentEntity document,
    required String name,
    String? folderId,
    Map<String, String?> corrections = const {},
  });
  Future<void> deleteDocument(String documentId);

  /// بيمسح المجلد والمستندات اللي جواه
  Future<void> deleteFolder(String folderId);

  /// قصاصة سطر من صورة الصفحة، أو null لو مفيش.
  Future<Uint8List?> getTextCrop(String documentId, int page, int block);

}
