import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/review/presentation/cubit/review_state.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';

class ReviewCubit extends Cubit<ReviewState> {
  ReviewCubit({
    required LibraryRepository repository,
    required OcrResult result,
    String? folderId,
  })  : _repository = repository,
        _documentId = result.documentId,
        _originalTexts = {
          for (final page in result.pages)
            for (final segment in page.segments) segment.id: segment.text,
        },
        super(
        ReviewState(
          pages: result.pages,
          name: result.suggestedName,
          folderId: folderId,
          initialFlagged: result.pages.fold<int>(
            0,
                (sum, page) =>
            sum + page.segments.where((s) => s.needsReview).length,
          ),
        ),
      ) {
    _loadFolders();
  }

  final LibraryRepository _repository;
  final String _documentId;
  final Map<String, String> _originalTexts;

  /// id -> النص الجديد، أو null لو المستخدم أكّد من غير تغيير
  final Map<String, String?> _corrections = {};

  final Map<String, Future<Uint8List?>> _crops = {};

  int _newLines = 0;

  /// صورة الجزء اللي اتقرا منه النص. [id] شكله "صفحة:block,block".
  Future<Uint8List?> crop(String id) => _crops[id] ??= _loadCrop(id);

  Future<Uint8List?> _loadCrop(String id) async {
    final match = RegExp(r'^(\d+):(\d+)').firstMatch(id);
    if (match == null) return null;
    try {
      return await _repository.getTextCrop(
        _documentId,
        int.parse(match[1]!),
        int.parse(match[2]!),
      );
    } on AppException {
      // الصورة مساعدة بس، فالمراجعة بتكمل من غيرها.
      return null;
    }
  }

  Future<void> _loadFolders() async {
    try {
      final folders = await _repository.getFolders();
      if (!isClosed) emit(state.copyWith(folders: folders));
    } on AppException {
      // لو فشل التحميل، القايمة بتفضل فاضية و"بدون مجلد" هو الاختيار الوحيد
    }
  }

  /// بيعمل فولدر ويختاره. بيرجع null لو نجح، أو مفتاح ترجمة الخطأ.
  Future<String?> createFolder(String name) async {
    try {
      final folder = await _repository.createFolder(name.trim());
      if (!isClosed) {
        emit(
          state.copyWith(
            folders: [...state.folders, folder],
            folderId: () => folder.id,
          ),
        );
      }
      return null;
    } on AppException catch (e) {
      return e.messageKey;
    }
  }

  void goToPage(int index) {
    if (index < 0 || index >= state.pages.length) return;
    emit(state.copyWith(pageIndex: index));
  }

  void setName(String value) => emit(state.copyWith(name: value));

  void setFolder(String? id) => emit(state.copyWith(folderId: () => id));

  /// رقم الصفحة على السيرفر من id أي وحدة فيها
  int _pageNumber(OcrPage page, int index) {
    final pattern = RegExp(r'^(?:add:|new:)?(\d+):');
    for (final segment in page.segments) {
      final match = pattern.firstMatch(segment.id);
      if (match != null) return int.parse(match[1]!);
    }
    return index + 1;
  }

  /// سطر ناقص بيتضاف في آخر الصفحة الحالية، وبيتبعت مع الحفظ
  void addLine(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = state.pageIndex;
    final page = state.pages[index];
    final id = 'new:${_pageNumber(page, index)}:${_newLines++}';
    _corrections[id] = trimmed;

    final updated = OcrPage(
      signatures: page.signatures,
      blocks: [
        ...page.blocks,
        OcrParagraph(
          isRtl: RegExp(r'[\u0600-\u06FF]').hasMatch(trimmed),
          segments: [OcrSegment(id: id, text: trimmed, reviewed: true)],
        ),
      ],
    );

    emit(
      state.copyWith(
        pages: [
          for (final (i, p) in state.pages.indexed) i == index ? updated : p,
        ],
      ),
    );
  }

  /// بيحط النص المصحح للجملة وبيعلّمها "اتراجعت".
  /// النص الفاضي معناه مسح، وبيتبعت للسيرفر وقت الحفظ.
  void confirmSegment(String id, String text) {
    final newText = text.trim();
    final pages = [
      for (final page in state.pages)
        page.mapSegments((segment) {
          if (segment.id != id) return segment;

          _corrections[id] = newText == _originalTexts[id] ? null : newText;
          return segment.copyWith(text: newText, reviewed: true);
        }),
    ];
    emit(state.copyWith(pages: pages));
  }

  Future<void> save() async {
    if (state.saveStatus == ReviewSaveStatus.saving) return;
    emit(state.copyWith(saveStatus: ReviewSaveStatus.saving));

    try {
      final document = await _repository.saveDocument(
        documentId: _documentId,
        name: state.name.trim(),
        folderId: state.folderId,
        text: state.pages.map((page) => page.plainText).join('\n\n'),
        corrections: Map.of(_corrections),
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          saveStatus: ReviewSaveStatus.idle,
          savedDocument: document,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          saveStatus: ReviewSaveStatus.failure,
          saveErrorKey: e.messageKey,
        ),
      );
    }
  }
}