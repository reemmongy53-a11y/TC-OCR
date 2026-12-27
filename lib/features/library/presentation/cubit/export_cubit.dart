// lib/features/library/presentation/cubit/export_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/library/data/file_saver.dart';
import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';

enum ExportStatus { idle, loading, done, failure }

class ExportState {
  const ExportState({
    this.format = ExportFormat.pdf,
    this.status = ExportStatus.idle,
    this.errorKey,
  });

  final ExportFormat format;
  final ExportStatus status;
  final String? errorKey;
}

class ExportCubit extends Cubit<ExportState> {
  ExportCubit(this._repository, this._documentId, {FileSaver? saver})
      : _saver = saver ?? FileSaver(),
        super(const ExportState());

  final LibraryRepository _repository;
  final String _documentId;
  final FileSaver _saver;

  void select(ExportFormat format) => emit(ExportState(format: format));

  Future<void> export(String name) async {
    // الحروف دي ممنوعة في أسماء الملفات.
    final clean = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim();
    if (clean.isEmpty || state.status == ExportStatus.loading) return;

    final format = state.format;
    emit(ExportState(format: format, status: ExportStatus.loading));

    try {
      final file =
      await _repository.exportDocument(_documentId, format, clean);
      final saved = await _saver.save(file);
      if (isClosed) return;
      emit(ExportState(
        format: format,
        status: saved ? ExportStatus.done : ExportStatus.idle,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(ExportState(
        format: format,
        status: ExportStatus.failure,
        errorKey: e is AppException ? e.messageKey : LocaleKeys.errUnknown,
      ));
    }
  }
}


