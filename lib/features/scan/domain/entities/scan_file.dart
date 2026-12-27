import 'dart:typed_data';

enum ScanFileType { image, pdf }

/// ملف مختار للمسح. بنخزن الـ bytes (مش المسار) عشان يشتغل على كل المنصات
/// بما فيها الويب، اللي مفيهوش مسارات ملفات.
class ScanFile {
  const ScanFile({
    required this.name,
    required this.bytes,
    required this.type,
  });

  final String name;
  final Uint8List bytes;
  final ScanFileType type;

  bool get isPdf => type == ScanFileType.pdf;
}
