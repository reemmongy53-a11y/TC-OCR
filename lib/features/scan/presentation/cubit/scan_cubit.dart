import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/scan/data/media_picker.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/presentation/cubit/scan_state.dart';

enum ScanSource { camera, gallery, pdf }

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(
      this._picker, {
        List<ScanFile> initialFiles = const [],
        this.folderId,
      }) : super(
    ScanState(
      files: initialFiles,
      // المعاينة بتبدأ بآخر ملف
      previewIndex: initialFiles.isEmpty ? 0 : initialFiles.length - 1,
    ),
  );

  final MediaPicker _picker;

  /// المجلد اللي بدأ منه المسح (null لو من الـ Home)
  final String? folderId;

  Future<void> add(ScanSource source) async {
    if (state.isPicking) return;
    emit(state.copyWith(isPicking: true));

    try {
      final picked = switch (source) {
        ScanSource.camera => await _picker.scanDocument(),
        ScanSource.gallery => await _picker.pickImages(),
        ScanSource.pdf => await _picker.pickPdfs(),
      };
      if (isClosed) return;

      final all = [...state.files, ...picked];
      emit(
        state.copyWith(
          files: all,
          // المعاينة بتروح لآخر ملف اتضاف
          previewIndex: picked.isEmpty ? state.previewIndex : all.length - 1,
          isPicking: false,
        ),
      );
    } on AppException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isPicking: false, errorKey: e.messageKey));
    }
  }

  void remove(int index) {
    final files = [...state.files]..removeAt(index);
    emit(
      state.copyWith(
        files: files,
        previewIndex: files.isEmpty
            ? 0
            : math.min(state.previewIndex, files.length - 1),
      ),
    );
  }

  void preview(int index) => emit(state.copyWith(previewIndex: index));
}