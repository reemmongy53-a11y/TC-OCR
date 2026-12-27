
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';

enum FoldersStatus { loading, success, failure }

class FoldersState {
  const FoldersState({
    this.status = FoldersStatus.loading,
    this.folders = const [],
  });

  final FoldersStatus status;
  final List<FolderEntity> folders;

  FoldersState copyWith({FoldersStatus? status, List<FolderEntity>? folders}) {
    return FoldersState(
      status: status ?? this.status,
      folders: folders ?? this.folders,
    );
  }
}