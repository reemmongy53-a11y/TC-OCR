
// lib/features/library/presentation/cubit/document_details_cubit.dart
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';

class DocumentDetailsState {
  const DocumentDetailsState({
    this.loading = true,
    this.content,
    this.folderName,
    this.pageIndex = 0,
  });

  final bool loading;

  /// null بعد التحميل معناه إنه فشل.
  final DocumentContent? content;
  final String? folderName;
  final int pageIndex;
}

class DocumentDetailsCubit extends Cubit<DocumentDetailsState> {
  DocumentDetailsCubit(this._repository, this.document)
      : super(const DocumentDetailsState()) {
    load();
  }

  final LibraryRepository _repository;
  final DocumentEntity document;
  final Map<int, Future<Uint8List?>> _images = {};

  Future<void> load() async {
    emit(const DocumentDetailsState());
    try {
      final content = await _repository.getDocumentContent(document.id);
      final folderName = await _folderName();
      if (isClosed) return;
      emit(DocumentDetailsState(
        loading: false,
        content: content,
        folderName: folderName,
      ));
    } on AppException {
      if (!isClosed) emit(const DocumentDetailsState(loading: false));
    }
  }

  Future<String?> _folderName() async {
    if (document.folderId == null) return null;
    try {
      for (final folder in await _repository.getFolders()) {
        if (folder.id == document.folderId) return folder.name;
      }
    } on AppException {
      // اسم المجلد مش مهم لدرجة إن الشاشة كلها تفشل.
    }
    return null;
  }

  /// بنحتفظ بالـ Future عشان الصورة ماتتحملش مع كل rebuild.
  Future<Uint8List?> image(int page) =>
      _images[page] ??= _repository.getPageImage(document.id, page);

  void goToPage(int index) => emit(DocumentDetailsState(
    loading: false,
    content: state.content,
    folderName: state.folderName,
    pageIndex: index,
  ));
}
