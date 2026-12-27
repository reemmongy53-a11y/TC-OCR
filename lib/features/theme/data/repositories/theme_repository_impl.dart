import 'package:scan_project/features/theme/data/datasources/theme_local_data_source.dart';
import 'package:scan_project/features/theme/domain/repositories/theme_repository.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  ThemeRepositoryImpl(this._localDataSource);

  final ThemeLocalDataSource _localDataSource;

  @override
  bool getIsDark() => _localDataSource.getIsDark();

  @override
  Future<void> saveIsDark(bool isDark) async {
    await _localDataSource.saveIsDark(isDark);
  }
}