import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/features/theme/domain/repositories/theme_repository.dart';

/// الحالة هي ThemeMode نفسه، فالـ MaterialApp بياخدها مباشرة.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._repository)
      : super(_repository.getIsDark() ? ThemeMode.dark : ThemeMode.light);

  final ThemeRepository _repository;

  /// بيتغيّر فوراً وبعدين بيتحفظ
  Future<void> setDark(bool isDark) async {
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
    await _repository.saveIsDark(isDark);
  }
}
