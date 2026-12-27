// lib/features/library/domain/entities/export_file.dart
import 'dart:typed_data';

/// [apiName] هو اسم الصيغة في مسار السيرفر.
enum ExportFormat {
  pdf('pdf'),
  docx('docx'),
  xlsx('xlsx'),
  txt('txt'),
  original('original');

  const ExportFormat(this.apiName);
  final String apiName;
}

class ExportFile {
  const ExportFile({required this.name, required this.bytes});

  /// الاسم بالامتداد.
  final String name;
  final Uint8List bytes;
}


