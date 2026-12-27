import 'package:scan_project/features/language/data/datasources/language_local_data_source.dart';
import 'package:scan_project/features/language/domain/repositories/language_repository.dart';

class LanguageRepositoryImpl implements LanguageRepository {
  final LanguageLocalDataSource _localDataSource;

  LanguageRepositoryImpl(this._localDataSource);

  @override
  String? getSavedLanguageCode() => _localDataSource.getCode();

  @override
  Future<void> saveLanguageCode(String code) async {
    await _localDataSource.saveCode(code);
  }
}