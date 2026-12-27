import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

class ScanState {
  const ScanState({
    this.files = const [],
    this.previewIndex = 0,
    this.isPicking = false,
    this.errorKey,
  });

  final List<ScanFile> files;
  final int previewIndex;
  final bool isPicking;
  final String? errorKey;

  /// ملحوظة: errorKey بيتمسح مع كل copyWith. مقصود، لأن الخطأ بيتعرض مرة واحدة (SnackBar).
  ScanState copyWith({
    List<ScanFile>? files,
    int? previewIndex,
    bool? isPicking,
    String? errorKey,
  }) {
    return ScanState(
      files: files ?? this.files,
      previewIndex: previewIndex ?? this.previewIndex,
      isPicking: isPicking ?? this.isPicking,
      errorKey: errorKey,
    );
  }
}
