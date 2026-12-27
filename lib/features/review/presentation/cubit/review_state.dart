import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';

enum ReviewSaveStatus { idle, saving, failure }

class ReviewState {
  const ReviewState({
    required this.pages,
    required this.name,
    required this.initialFlagged,
    this.pageIndex = 0,
    this.folderId,
    this.folders = const [],
    this.saveStatus = ReviewSaveStatus.idle,
    this.saveErrorKey,
    this.savedDocument,
  });

  final List<OcrPage> pages;
  final int pageIndex;
  final String name;
  final String? folderId;
  final List<FolderEntity> folders;

  /// عدد الجمل اللي كانت محتاجة مراجعة في الأول (عشان نعرض "كلها اتراجعت")
  final int initialFlagged;

  final ReviewSaveStatus saveStatus;
  final String? saveErrorKey;

  /// بتتملي لما الحفظ ينجح (الشاشة بتنتقل لشاشة النجاح)
  final DocumentEntity? savedDocument;

  /// الجمل المحتاجة مراجعة بترتيب المستند، ومعاها رقم الصفحة
  List<({int page, OcrSegment segment})> get flaggedSegments => [
    for (var i = 0; i < pages.length; i++)
      for (final segment in pages[i].segments)
        if (segment.needsReview) (page: i, segment: segment),
  ];

  int get flaggedCount => flaggedSegments.length;

  ReviewState copyWith({
    List<OcrPage>? pages,
    int? pageIndex,
    String? name,
    // دالة عشان نقدر نحط null صراحةً ("بدون مجلد")
    String? Function()? folderId,
    List<FolderEntity>? folders,
    ReviewSaveStatus? saveStatus,
    String? saveErrorKey,
    DocumentEntity? savedDocument,
  }) {
    return ReviewState(
      pages: pages ?? this.pages,
      pageIndex: pageIndex ?? this.pageIndex,
      name: name ?? this.name,
      initialFlagged: initialFlagged,
      folderId: folderId != null ? folderId() : this.folderId,
      folders: folders ?? this.folders,
      saveStatus: saveStatus ?? this.saveStatus,
      saveErrorKey: saveErrorKey ?? this.saveErrorKey,
      savedDocument: savedDocument ?? this.savedDocument,
    );
  }
}