enum LanguageStatus { initial, saving, saved, failure }

class LanguageState {
  final String selectedCode;
  final LanguageStatus status;

  const LanguageState({
    required this.selectedCode,
    this.status = LanguageStatus.initial,
  });

  LanguageState copyWith({String? selectedCode, LanguageStatus? status}) {
    return LanguageState(
      selectedCode: selectedCode ?? this.selectedCode,
      status: status ?? this.status,
    );
  }
}
