import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/folders_state.dart';

class FoldersCubit extends Cubit<FoldersState> {
  FoldersCubit(this._repository) : super(const FoldersState()) {
    load();
    // عدد المستندات في كل مجلد بيتحدث لما مستند جديد يتحفظ
    _changesSubscription = _repository.changes.listen((_) => load());
  }

  final LibraryRepository _repository;
  StreamSubscription<void>? _changesSubscription;

  Future<void> load() async {
    emit(state.copyWith(status: FoldersStatus.loading));
    try {
      final folders = await _repository.getFolders();
      if (isClosed) return;
      emit(FoldersState(status: FoldersStatus.success, folders: folders));
    } on AppException {
      if (isClosed) return;
      emit(state.copyWith(status: FoldersStatus.failure));
    }
  }

  /// بيرجّع null لو نجح، أو مفتاح رسالة الخطأ لو فشل (الـ sheet هي اللي بتعرضه)
  Future<String?> create(String name) async {
    try {
      final folder = await _repository.createFolder(name);
      if (!isClosed) {
        emit(
          state.copyWith(
            status: FoldersStatus.success,
            folders: [folder, ...state.folders],
          ),
        );
      }
      return null;
    } on AppException catch (e) {
      return e.messageKey;
    }
  }

  @override
  Future<void> close() {
    _changesSubscription?.cancel();
    return super.close();
  }
}