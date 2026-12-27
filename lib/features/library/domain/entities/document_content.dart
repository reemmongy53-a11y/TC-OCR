
// lib/features/library/domain/entities/document_content.dart
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';

/// محتوى مستند محفوظ. [pageNumbers] أرقام الصفحات عند السيرفر بنفس ترتيب [pages].
class DocumentContent {
  const DocumentContent({required this.pages, required this.pageNumbers});

  final List<OcrPage> pages;
  final List<int> pageNumbers;
}

