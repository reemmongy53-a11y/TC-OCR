
// lib/features/library/data/models/document_model.dart
import 'package:scan_project/features/library/domain/entities/document_entity.dart';

class DocumentModel extends DocumentEntity {
  const DocumentModel({
    required super.id,
    required super.reference,
    required super.title,
    required super.date,
    required super.kind,
    super.amount,
    super.currency,
    super.folderId,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final folder = json['folder'] as Map<String, dynamic>?;

    return DocumentModel(
      id: json['id'] as String,
      reference: summary['invoice_number'] as String? ?? '',
      title: json['title'] as String? ?? '',
      // تاريخ الرفع، وهو نفس اللي الفلتر بيشتغل عليه.
      date: DateTime.parse(json['created_at'] as String).toLocal(),
      kind: json['kind'] == 'invoice'
          ? DocumentKind.invoice
          : DocumentKind.other,
      amount: double.tryParse(summary['total'] as String? ?? ''),
      currency: summary['currency'] as String? ?? '',
      folderId: folder?['id'] as String?,
    );
  }
}
