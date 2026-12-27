import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';

enum ProcessingStatus { processing, failure, rejected, success }

class ProcessingState {
  const ProcessingState({
    this.status = ProcessingStatus.processing,
    this.progress = 0,
    this.result,
    this.rejectedPages = const [],
  });

  final ProcessingStatus status;

  /// من 0.0 لـ 1.0
  final double progress;
  final OcrResult? result;
  final List<int> rejectedPages;
}