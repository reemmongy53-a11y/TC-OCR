import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

/// بيغلّف باكدجات اختيار الملفات والمسح. أي شاشة أو Cubit بتتعامل معاه هو بس،
/// فلو غيرنا باكدج بعدين التغيير بيبقى في مكان واحد.
///
/// - scanDocument: سكانر المستندات (موبايل). على الويب والديسكتوب بيرجع لاختيار صور.
/// - pickImages: اختيار صور من المعرض.
/// - pickPdfs: اختيار ملفات PDF.
class MediaPicker {
  MediaPicker({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  /// أقصى عدد صفحات في جلسة مسح واحدة
  static const int _maxScanPages = 10;

  final ImagePicker _imagePicker;

  /// السكانر شغال على أندرويد وiOS بس
  bool get _canUseDocumentScanner =>
      !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);

  Future<List<ScanFile>> scanDocument() => _guard(() async {
    if (_canUseDocumentScanner) return _scanWithDocumentScanner();

    // ويب/ديسكتوب: مفيش سكانر، فنرجع للكاميرا العادية أو اختيار الصور
    if (!_imagePicker.supportsImageSource(ImageSource.camera)) {
      return _pickImages();
    }
    final photo = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (photo == null) return <ScanFile>[];
    return [await _toScanFile(photo)];
  });

  Future<List<ScanFile>> pickImages() => _guard(_pickImages);

  Future<List<ScanFile>> pickPdfs() => _guard(() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    return [
      for (final file in files)
        ScanFile(
          name: file.name,
          bytes: await file.readAsBytes(),
          type: ScanFileType.pdf,
        ),
    ];
  });

  Future<List<ScanFile>> _scanWithDocumentScanner() async {
    final paths = await CunningDocumentScanner.getPictures(
      noOfPages: _maxScanPages,
      // iOS بيحفظ PNG افتراضياً وده تقيل، فبنطلب JPEG
      iosScannerOptions: IosScannerOptions(
        imageFormat: IosImageFormat.jpg,
        jpgCompressionQuality: 0.8,
      ),
    );

    // null يعني المستخدم لغى
    if (paths == null || paths.isEmpty) return <ScanFile>[];

    final files = <ScanFile>[];
    for (final path in paths) {
      final image = XFile(path);
      files.add(
        ScanFile(
          name: image.name,
          bytes: await image.readAsBytes(),
          type: ScanFileType.image,
        ),
      );
    }

    // على أندرويد الملفات بتفضل متخزنة مش بتتمسح لوحدها. إحنا خدنا الـ bytes
    // فبنمسح النسخ المؤقتة.
    try {
      await CunningDocumentScanner.cleanCache();
    } catch (_) {
      // مش مهم لو فشل المسح
    }

    return files;
  }

  Future<List<ScanFile>> _pickImages() async {
    final images = await _imagePicker.pickMultiImage(imageQuality: 90);
    return [for (final image in images) await _toScanFile(image)];
  }

  Future<ScanFile> _toScanFile(XFile file) async {
    return ScanFile(
      name: file.name,
      bytes: await file.readAsBytes(),
      type: ScanFileType.image,
    );
  }

  Future<List<ScanFile>> _guard(
      Future<List<ScanFile>> Function() action,
      ) async {
    try {
      return await action();
    } on CunningDocumentScannerException catch (e) {
      final text = '${e.code} ${e.message}'.toLowerCase();
      final denied = text.contains('denied') || text.contains('permission');
      throw AppException(
        denied ? LocaleKeys.errPermission : LocaleKeys.errPickFailed,
      );
    } on PlatformException catch (e) {
      final denied = e.code.contains('denied') || e.code.contains('permission');
      throw AppException(
        denied ? LocaleKeys.errPermission : LocaleKeys.errPickFailed,
      );
    } catch (_) {
      throw const AppException(LocaleKeys.errPickFailed);
    }
  }
}