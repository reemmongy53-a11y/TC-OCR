import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_state.dart';

/// بيخدم شاشتين: History (بفلتر الفترة) وInside Folder (بـ folderId).
class DocumentsCubit extends Cubit<DocumentsState> {
  DocumentsCubit(
      this._repository, {
        this.folderId,
        HistoryPeriod initialPeriod = HistoryPeriod.all,
      }) : super(DocumentsState(period: initialPeriod)) {
    load();
    // لما مستند جديد يتحفظ القايمة بتتحدث لوحدها
    _changesSubscription = _repository.changes.listen((_) => load());
  }

  final LibraryRepository _repository;
  final String? folderId;

  StreamSubscription<void>? _changesSubscription;
  Timer? _debounce;
  DateTime? _customFrom;
  DateTime? _customTo;

  /// رقم الطلب الأخير: أي رد جاي لطلب أقدم بيتتجاهل
  int _requestId = 0;

  DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

  /// (from شامل، to غير شامل)
  (DateTime?, DateTime?) _range() {
    final today = _day(DateTime.now());
    final tomorrow = today.add(const Duration(days: 1));

    switch (state.period) {
      case HistoryPeriod.all:
        return (null, null);
      case HistoryPeriod.today:
        return (today, tomorrow);
      case HistoryPeriod.week:
      // الأسبوع بيبدأ من الاثنين
        return (today.subtract(Duration(days: today.weekday - 1)), tomorrow);
      case HistoryPeriod.month:
        return (
        DateTime(today.year, today.month, 1),
        DateTime(today.year, today.month + 1, 1),
        );
      case HistoryPeriod.custom:
        final from = _customFrom;
        final to = _customTo;
        if (from == null || to == null) return (null, null);
        return (from, to.add(const Duration(days: 1)));
    }
  }

  Future<void> load() async {
    final requestId = ++_requestId;
    emit(state.copyWith(status: DocumentsStatus.loading));

    final (from, to) = _range();

    try {
      final documents = await _repository.getDocuments(
        query: state.query,
        from: from,
        to: to,
        folderId: folderId,
      );
      if (isClosed || requestId != _requestId) return;
      emit(
        state.copyWith(status: DocumentsStatus.success, documents: documents),
      );
    } on AppException catch (e) {
      if (isClosed || requestId != _requestId) return;
      emit(
        state.copyWith(status: DocumentsStatus.failure, errorKey: e.messageKey),
      );
    }
  }

  /// البحث بيستنى 300ms بعد آخر حرف عشان مانبعتش طلب مع كل ضغطة
  void setQuery(String value) {
    emit(state.copyWith(query: value));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  void setPeriod(HistoryPeriod period) {
    emit(state.copyWith(period: period));
    load();
  }

  void setCustomRange(DateTime from, DateTime to) {
    _customFrom = _day(from);
    _customTo = _day(to);
    emit(state.copyWith(period: HistoryPeriod.custom));
    load();
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _changesSubscription?.cancel();
    return super.close();
  }
}