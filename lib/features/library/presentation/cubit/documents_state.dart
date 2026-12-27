
import 'package:scan_project/features/library/domain/entities/document_entity.dart';

enum DocumentsStatus { loading, success, failure }

enum HistoryPeriod { all, today, week, month, custom }

class DocumentsState {
  const DocumentsState({
    this.status = DocumentsStatus.loading,
    this.documents = const [],
    this.query = '',
    this.period = HistoryPeriod.all,
    this.errorKey,
  });

  final DocumentsStatus status;
  final List<DocumentEntity> documents;
  final String query;
  final HistoryPeriod period;
  final String? errorKey;

  /// errorKey بيتمسح مع كل copyWith (بيتعرض مع حالة failure بس)
  DocumentsState copyWith({
    DocumentsStatus? status,
    List<DocumentEntity>? documents,
    String? query,
    HistoryPeriod? period,
    String? errorKey,
  }) {
    return DocumentsState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      query: query ?? this.query,
      period: period ?? this.period,
      errorKey: errorKey,
    );
  }
}