enum DocumentKind { invoice, customs, receipt, other }

/// مستند ممسوح. مش دايماً فاتورة، فالمبلغ اختياري.
class DocumentEntity {
  const DocumentEntity({
    required this.id,
    required this.reference,
    required this.title,
    required this.date,
    required this.kind,
    this.amount,
    this.currency = 'USD',
    this.folderId,
  });

  final String id;

  /// رقم المرجع (INV-2026-0841)
  final String reference;

  /// الاسم (اسم المورّد مثلاً)
  final String title;
  final DateTime date;
  final DocumentKind kind;
  final double? amount;
  final String currency;
  final String? folderId;
}
