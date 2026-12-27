import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/rejected_images_exception.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/domain/repositories/ocr_repository.dart';
import 'package:scan_project/features/scan/presentation/cubit/processing_state.dart';

class ProcessingCubit extends Cubit<ProcessingState> {
  ProcessingCubit(this._repository, this._files)
      : super(const ProcessingState()) {
    start();
  }

  final OcrRepository _repository;
  final List<ScanFile> _files;

  StreamSubscription<OcrProgress>? _subscription;

  /// بتتنادى في الأول وعند Retry
  void start() {
    _subscription?.cancel();
    emit(const ProcessingState());

    _subscription = _repository.processDocuments(_files).listen(
          (event) {
        final result = event.result;
        if (result != null) {
          emit(
            ProcessingState(
              status: ProcessingStatus.success,
              progress: 1,
              result: result,
            ),
          );
        } else {
          emit(ProcessingState(progress: event.value));
        }
      },
      onError: (Object error) {
        emit(
          error is RejectedImagesException
              ? ProcessingState(
            status: ProcessingStatus.rejected,
            rejectedPages: error.pages,
          )
              : const ProcessingState(status: ProcessingStatus.failure),
        );
      },
    );
  }

  @override
  Future<void> close() {
    // إلغاء الاشتراك = إلغاء المعالجة (زرار Cancel أو الرجوع)
    _subscription?.cancel();
    return super.close();
  }
}