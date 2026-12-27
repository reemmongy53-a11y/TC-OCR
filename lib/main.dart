import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_theme.dart';
import 'package:scan_project/core/localization/app_languages.dart';
import 'package:scan_project/core/network/dio_client.dart';
import 'package:scan_project/features/scan/data/datasources/fake_ocr_remote_data_source.dart';
import 'package:scan_project/features/scan/data/datasources/ocr_remote_data_source.dart';
import 'package:scan_project/features/scan/data/datasources/ocr_remote_data_source_impl.dart';
import 'package:scan_project/features/scan/data/media_picker.dart';
import 'package:scan_project/features/scan/domain/repositories/ocr_repository.dart';
import 'package:scan_project/features/scan/domain/repositories/ocr_repository_impl.dart';
import 'package:scan_project/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:scan_project/features/auth/data/datasources/auth_remote_data_source_imp.dart';
import 'package:scan_project/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:scan_project/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';
import 'package:scan_project/features/auth/presentation/view/login_screen.dart';
import 'package:scan_project/features/language/data/datasources/language_local_data_source.dart';
import 'package:scan_project/features/language/data/repositories/language_repository_impl.dart';
import 'package:scan_project/features/language/domain/repositories/language_repository.dart';
import 'package:scan_project/features/language/presentation/cubit/language_cubit.dart';
import 'package:scan_project/features/language/presentation/view/language_screen.dart';
import 'package:scan_project/features/library/data/datasources/fake_library_remote_data_source.dart';
import 'package:scan_project/features/library/data/datasources/library_remote_data_source.dart';
import 'package:scan_project/features/library/data/datasources/library_remote_data_source_impl.dart';
import 'package:scan_project/features/library/data/repositories/library_repository_impl.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/theme/data/datasources/theme_local_data_source.dart';
import 'package:scan_project/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:scan_project/features/theme/domain/repositories/theme_repository.dart';
import 'package:scan_project/features/shell/presentation/main_shell.dart';
import 'package:scan_project/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// بيخلينا ننقل المستخدم من برة الـ widgets (لما الجلسة تنتهي).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  const useFake = bool.fromEnvironment('USE_FAKE', defaultValue: false);
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await EasyLocalization.ensureInitialized();
  // بيانات التواريخ لكل اللغات (لتنسيق التواريخ بالعربي والتركي)
  await initializeDateFormatting();

  final prefs = await SharedPreferences.getInstance();

  final LanguageRepository languageRepository =
  LanguageRepositoryImpl(LanguageLocalDataSource(prefs));
  final ThemeRepository themeRepository =
  ThemeRepositoryImpl(ThemeLocalDataSource(prefs));

  final realAuth = useFake
      ? null
      : AuthRemoteDataSourceImpl(dio: DioClient.dio, tokens: DioClient.tokens);
  final AuthRemoteDataSource authDataSource =
      realAuth ?? FakeAuthRemoteDataSource();
  final authRepository =
  AuthRepositoryImpl(authDataSource, session: realAuth);
  // قبل runApp عشان نعرف نفتح أنهي شاشة، والـ splash لسه ظاهر.
  await authRepository.restoreSession();

  final OcrRemoteDataSource ocrDataSource = useFake
      ? FakeOcrRemoteDataSource()
      : OcrRemoteDataSourceImpl(DioClient.dio);
  final OcrRepository ocrRepository = OcrRepositoryImpl(ocrDataSource);
  final LibraryRemoteDataSource libraryDataSource = useFake
      ? FakeLibraryRemoteDataSource()
      : LibraryRemoteDataSourceImpl(DioClient.dio);
  final LibraryRepository libraryRepository =
  LibraryRepositoryImpl(libraryDataSource);

  DioClient.onSessionExpired = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          (_) => false,
    );
  };

  final savedCode = languageRepository.getSavedLanguageCode();

  runApp(
    EasyLocalization(
      supportedLocales: AppLanguages.locales,
      path: 'assets/translations',
      fallbackLocale: AppLanguages.fallbackLocale,
      startLocale: Locale(savedCode ?? AppLanguages.defaultCode),
      saveLocale: false,
      child: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LanguageRepository>.value(
            value: languageRepository,
          ),
          RepositoryProvider<AuthRepository>.value(value: authRepository),
          RepositoryProvider<OcrRepository>.value(value: ocrRepository),
          RepositoryProvider<LibraryRepository>.value(
            value: libraryRepository,
          ),
          RepositoryProvider<MediaPicker>(create: (_) => MediaPicker()),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<LanguageCubit>(
              create: (_) => LanguageCubit(languageRepository),
            ),
            BlocProvider<ThemeCubit>(
              create: (_) => ThemeCubit(themeRepository),
            ),
          ],
          child: MyApp(
            hasChosenLanguage: savedCode != null,
            isLoggedIn: authRepository.currentUser != null,
          ),
        ),
      ),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.hasChosenLanguage,
    required this.isLoggedIn,
  });

  final bool hasChosenLanguage;
  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    // الثيم بيتبنى من جديد لما المستخدم يبدّل الدارك مود
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          // ترجمة easy_localization + ترجمات ويدجتس material_ui
          localizationsDelegates: [
            ...context.localizationDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(context.locale),
          darkTheme: AppTheme.dark(context.locale),
          themeMode: themeMode,
          home: !hasChosenLanguage
              ? const LanguageScreen(isFirstLaunch: true)
              : isLoggedIn
              ? const MainShell()
              : const LoginScreen(),
        );
      },
    );
  }
}
