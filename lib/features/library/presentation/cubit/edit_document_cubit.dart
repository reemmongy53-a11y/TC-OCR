// lib/features/library/presentation/cubit/edit_document_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';

class EditDocumentState {
  const EditDocumentState({
    required this.name,
    this.folderId,
    this.folders = const [],
    this.saving = false,
    this.errorKey,
    this.saved,
  });

  final String name;
  final String? folderId;
  final List<FolderEntity> folders;
  final bool saving;
  final String? errorKey;

  /// بيتملي لما الحفظ ينجح.
  final DocumentEntity? saved;

  EditDocumentState copyWith({
    String? name,
    String? Function()? folderId,
    List<FolderEntity>? folders,
    bool? saving,
    String? errorKey,
    DocumentEntity? saved,
  }) =>
      EditDocumentState(
        name: name ?? this.name,
        folderId: folderId != null ? folderId() : this.folderId,
        folders: folders ?? this.folders,
        saving: saving ?? this.saving,
        // الخطأ بيتمسح مع أي تغيير.
        errorKey: errorKey,
        saved: saved ?? this.saved,
      );
}

class EditDocumentCubit extends Cubit<EditDocumentState> {
  EditDocumentCubit(this._repository, this.document)
      : super(EditDocumentState(
    name: document.title,
    folderId: document.folderId,
  )) {
    _loadFolders();
  }

  final LibraryRepository _repository;
  final DocumentEntity document;

  /// id -> النص الجديد
  final Map<String, String?> _corrections = {};

  Future<void> _loadFolders() async {
    try {
      final folders = await _repository.getFolders();
      if (!isClosed) emit(state.copyWith(folders: folders));
    } on AppException {
      // المجلد الحالي بيفضل زي ما هو.
    }
  }

  void setName(String value) => emit(state.copyWith(name: value));

  void setFolder(String? id) => emit(state.copyWith(folderId: () => id));

  void setText(String id, String value, String original) {
    if (value == original) {
      _corrections.remove(id);
    } else {
      _corrections[id] = value;
    }
  }

  Future<void> save() async {
    if (state.saving || state.name.trim().isEmpty) return;
    emit(state.copyWith(saving: true));

    try {
      final saved = await _repository.updateDocument(
        document: document,
        name: state.name.trim(),
        folderId: state.folderId,
        corrections: Map.of(_corrections),
      );
      if (!isClosed) emit(state.copyWith(saving: false, saved: saved));
    } on AppException catch (e) {
      if (!isClosed) {
        emit(state.copyWith(saving: false, errorKey: e.messageKey));
      }
    }
  }
}
