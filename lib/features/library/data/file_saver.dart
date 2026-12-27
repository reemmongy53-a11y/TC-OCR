
// lib/features/library/data/file_saver.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:scan_project/features/library/domain/entities/export_file.dart';

/// غلاف للباكدج، زي MediaPicker.
class FileSaver {
  /// false لو المستخدم قفل نافذة الحفظ.
  Future<bool> save(ExportFile file) async {
    final uri = await FilePicker.saveFile(
      fileName: file.name,
      bytes: file.bytes,
    );
    // على الويب المتصفح بينزّل الملف على طول ومفيش مسار يرجع.
    return kIsWeb || uri != null;
  }
}

