import 'dart:convert';
import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'dart:typed_data';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/library/data/datasources/library_remote_data_source.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';

/// داتا وهمية لحد ما الباك اند يتوصل. التواريخ نسبية لليوم عشان الفلاتر تطلّع نتايج.
/// failFirstSave: أول حفظ بيفشل عشان تختبري Save failed والـ Retry.
class FakeLibraryRemoteDataSource implements LibraryRemoteDataSource {
  FakeLibraryRemoteDataSource({this.failFirstSave = true}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime ago(int days) =>
        today.subtract(Duration(days: days)).add(const Duration(hours: 10));

    void seed(
        String id,
        String reference,
        String title,
        int daysAgo,
        DocumentKind kind,
        double? amount,
        String folderId,
        String text,
        ) {
      _records.add((
      doc: DocumentEntity(
        id: id,
        reference: reference,
        title: title,
        date: ago(daysAgo),
        kind: kind,
        amount: amount,
        folderId: folderId,
      ),
      text: text,
      ));
    }

    seed('d1', 'INV-2026-0841', 'Bosphorus Denim Mills', 0, DocumentKind.invoice,
        4820, 'f1', 'raw denim 12oz indigo roll 1200 meters');
    seed('d2', 'INV-2026-0790', 'Al-Nile Cotton Co.', 0, DocumentKind.invoice,
        11200, 'f1', 'cotton fabric bales قطن خام');
    seed('d3', 'INV-2026-0712', 'Anadolu Indigo Dyes', 2, DocumentKind.invoice,
        6350, 'f1', 'indigo dye powder kg boya');
    seed('d4', 'VCV-1042', 'Marmara Zipper Works', 0, DocumentKind.receipt, 980,
        'f3', 'metal zippers 18cm fermuar');
    seed('d5', 'CUS-2026-319', 'Port Freight Clearance', 1, DocumentKind.customs,
        2150, 'f2', 'customs clearance container gümrük');
    seed('d6', 'INV-2026-0655', 'Izmir Button Trading', 9, DocumentKind.invoice,
        1480, 'f3', 'rivets buttons düğme');
    seed('d7', 'ELC-2026-11', 'Factory Electricity Bill', 20, DocumentKind.other,
        3300, 'f4', 'electricity kwh فاتورة كهرباء');
    seed('d8', 'AUD-Q4-001', 'Q4 Audit Summary', 45, DocumentKind.other, null,
        'f5', 'audit summary findings تدقيق');
  }

  final bool failFirstSave;
  int _saveAttempts = 0;

  final List<({DocumentEntity doc, String text})> _records = [];

  final List<({String id, String name})> _folders = [
    (id: 'f1', name: 'Denim Suppliers'),
    (id: 'f2', name: 'Customs & Freight'),
    (id: 'f3', name: 'Trim & Hardware'),
    (id: 'f4', name: 'Utility & Factory'),
    (id: 'f5', name: '2026 Q4 Audits'),
  ];

  Future<void> _wait() =>
      Future<void>.delayed(const Duration(milliseconds: 450));

  @override
  Future<List<DocumentEntity>> getDocuments({
    String query = '',
    DateTime? from,
    DateTime? to,
    String? folderId,
  }) async {
    await _wait();

    final q = query.trim().toLowerCase();

    final result = _records.where((record) {
      final doc = record.doc;
      if (folderId != null && doc.folderId != folderId) return false;
      if (from != null && doc.date.isBefore(from)) return false;
      if (to != null && !doc.date.isBefore(to)) return false;
      if (q.isEmpty) return true;
      return doc.reference.toLowerCase().contains(q) ||
          doc.title.toLowerCase().contains(q) ||
          record.text.toLowerCase().contains(q);
    }).map((record) => record.doc).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return result;
  }

  @override
  Future<List<FolderEntity>> getFolders() async {
    await _wait();
    return [for (final folder in _folders) _toEntity(folder)];
  }

  @override
  Future<FolderEntity> createFolder(String name) async {
    await _wait();

    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const AppException(LocaleKeys.errRequired);
    }
    final exists =
    _folders.any((f) => f.name.toLowerCase() == trimmed.toLowerCase());
    if (exists) {
      throw const AppException(LocaleKeys.errFolderExists);
    }

    final folder = (id: 'f${_folders.length + 1}', name: trimmed);
    _folders.insert(0, folder);
    return _toEntity(folder);
  }

  @override
  Future<DocumentEntity> saveDocument({
    required String documentId,
    required String name,
    String? folderId,
    required String text,
    Map<String, String?> corrections = const {},
  }) async {
    await _wait();

    _saveAttempts++;
    if (failFirstSave && _saveAttempts == 1) {
      throw const AppException(LocaleKeys.errSaveConnection);
    }

    // "QA-2026-418 Quality Report" -> المرجع "QA-2026-418" والاسم "Quality Report"
    final trimmed = name.trim();
    final space = trimmed.indexOf(' ');
    final doc = DocumentEntity(
      id: 'd${_records.length + 1}',
      reference: space == -1 ? trimmed : trimmed.substring(0, space),
      title: space == -1 ? trimmed : trimmed.substring(space + 1).trim(),
      date: DateTime.now(),
      kind: DocumentKind.other,
      folderId: folderId,
    );

    _records.insert(0, (doc: doc, text: text));
    return doc;
  }

  FolderEntity _toEntity(({String id, String name}) folder) {
    final count = _records.where((r) => r.doc.folderId == folder.id).length;
    return FolderEntity(
      id: folder.id,
      name: folder.name,
      documentCount: count,
    );
  }

  @override
  Future<DocumentContent> getDocumentContent(String documentId) async {
    await _wait();
    return const DocumentContent(
      pages: [
        OcrPage(
          blocks: [
            OcrParagraph(
              segments: [OcrSegment(id: 'd1', text: 'Quality Report')],
              isHeading: true,
            ),
            OcrParagraph(
              segments: [
                OcrSegment(id: 'd2', text: 'تمت مراجعة عينات النسيج.'),
              ],
              isRtl: true,
            ),
          ],
        ),
      ],
      pageNumbers: [1],
    );
  }

  @override
  Future<Uint8List?> getPageImage(String documentId, int page) async => null;


  @override
  Future<ExportFile> exportDocument(
      String documentId,
      ExportFormat format,
      String fileName,
      ) async {
    await _wait();
    // الـ Fake مابيولدش PDF أو Word حقيقي، فبيرجّع نص دايماً.
    return ExportFile(
      name: '$fileName.txt',
      bytes: Uint8List.fromList(utf8.encode('Sample export: $documentId')),
    );
  }
  @override
  Future<void> deleteDocument(String documentId) async {
    await _wait();
    _records.removeWhere((r) => r.doc.id == documentId);
  }

  @override
  Future<void> deleteFolder(String folderId) async {
    await _wait();
    _records.removeWhere((r) => r.doc.folderId == folderId);
    _folders.removeWhere((f) => f.id == folderId);
  }

  @override
  Future<DocumentEntity> updateDocument({
    required DocumentEntity document,
    required String name,
    String? folderId,
    Map<String, String?> corrections = const {},
  }) async {
    await _wait();

    final updated = DocumentEntity(
      id: document.id,
      reference: document.reference,
      title: name.trim(),
      date: document.date,
      kind: document.kind,
      amount: document.amount,
      currency: document.currency,
      folderId: folderId,
    );

    final i = _records.indexWhere((r) => r.doc.id == document.id);
    if (i != -1) _records[i] = (doc: updated, text: _records[i].text);
    return updated;
  }

  @override
  Future<Uint8List?> getTextCrop(String documentId, int page, int block) async =>
      null;

}
