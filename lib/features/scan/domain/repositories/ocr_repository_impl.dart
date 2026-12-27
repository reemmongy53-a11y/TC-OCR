import 'package:scan_project/features/scan/data/datasources/ocr_remote_data_source.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/domain/repositories/ocr_repository.dart';

class OcrRepositoryImpl implements OcrRepository {
  OcrRepositoryImpl(this._remote);

  final OcrRemoteDataSource _remote;

  @override
  Stream<OcrProgress> processDocuments(List<ScanFile> files) =>
      _remote.process(files);
}
