import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/features/scan/data/media_picker.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/presentation/cubit/scan_cubit.dart';
import 'package:scan_project/features/scan/presentation/view/scan_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';

/// بيفتح الاختيار (معرض / PDF / سكانر) على طول،
/// وشاشة المراجعة بتظهر بس لو المستخدم اختار حاجة.
abstract class ScanLauncher {
  static bool _busy = false;

  /// [folderId]: لو المسح بدأ من جوه مجلد، المستند بيتحفظ فيه كمجلد مبدئي
  static Future<void> start(
      BuildContext context,
      ScanSource source, {
        String? folderId,
      }) async {
    // منع الضغط المتكرر وقت ما الاختيار مفتوح
    if (_busy) return;
    _busy = true;

    final picker = context.read<MediaPicker>();

    try {
      final List<ScanFile> files = switch (source) {
        ScanSource.camera => await picker.scanDocument(),
        ScanSource.gallery => await picker.pickImages(),
        ScanSource.pdf => await picker.pickPdfs(),
      };

      // لغى الاختيار، أو الشاشة اتقفلت أثناء الانتظار
      if (files.isEmpty || !context.mounted) return;

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ScanScreen(initialFiles: files, folderId: folderId),
        ),
      );
    } on AppException catch (e) {
      if (context.mounted) showAuthError(context, e.messageKey);
    } finally {
      _busy = false;
    }
  }
}