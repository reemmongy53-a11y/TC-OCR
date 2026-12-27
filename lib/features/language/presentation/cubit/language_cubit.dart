import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_project/features/language/domain/repositories/language_repository.dart';
import '../../../../core/localization/app_languages.dart';
import 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  final LanguageRepository _repository;

  LanguageCubit(this._repository)
      : super(
    LanguageState(
      selectedCode: _repository.getSavedLanguageCode() ??
          AppLanguages.defaultCode,
    ),
  );

  void select(String code) {
    emit(state.copyWith(selectedCode: code, status: LanguageStatus.initial));
  }

  Future<void> save() async {
    emit(state.copyWith(status: LanguageStatus.saving));
    try {
      await _repository.saveLanguageCode(state.selectedCode);
      emit(state.copyWith(status: LanguageStatus.saved));
    } catch (_) {
      emit(state.copyWith(status: LanguageStatus.failure));
    }
  }
}