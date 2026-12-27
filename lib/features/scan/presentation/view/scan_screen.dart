import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/base/app_theme.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/data/media_picker.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/presentation/cubit/scan_cubit.dart';
import 'package:scan_project/features/scan/presentation/cubit/scan_state.dart';
import 'package:scan_project/features/scan/presentation/view/processing_screen.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/review/presentation/view/review_screen.dart';

/// شاشة مراجعة الصفحات قبل الرفع. دايماً غامقة (زي التصميم) بغض النظر عن ثيم التطبيق.
/// بتتفتح بعد ما المستخدم يختار ملفات من الـ Home (انظر ScanLauncher).
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key, this.initialFiles = const [], this.folderId});

  /// الملفات اللي اتختارت قبل فتح الشاشة
  final List<ScanFile> initialFiles;

  /// المجلد اللي بدأ منه المسح (لو من جوه مجلد)
  final String? folderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ScanCubit(
        context.read<MediaPicker>(),
        initialFiles: initialFiles,
        folderId: folderId,
      ),
      child: Theme(
        data: AppTheme.dark(context.locale),
        child: const _ScanView(),
      ),
    );
  }
}

class _ScanView extends StatelessWidget {
  const _ScanView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanCubit, ScanState>(
      listenWhen: (prev, curr) =>
      curr.errorKey != null && prev.errorKey != curr.errorKey,
      listener: (context, state) => showAuthError(context, state.errorKey),
      child: Scaffold(
        backgroundColor: AppColor.black,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // شاشة قصيرة (landscape / نافذة صغيرة): كل حاجة بتسكرول
                    final compact = constraints.maxHeight < 640;

                    final content = Column(
                      mainAxisSize:
                      compact ? MainAxisSize.min : MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        const _TopBar(),
                        const SizedBox(height: 12),
                        if (compact)
                          const SizedBox(height: 280, child: _PreviewArea())
                        else
                          const Expanded(child: _PreviewArea()),
                        const SizedBox(height: 12),
                        const _SelectedStrip(),
                        const _CaptureBar(),
                        const _ConfirmButton(),
                        const SizedBox(height: 16),
                      ],
                    );

                    return compact
                        ? SingleChildScrollView(child: content)
                        : content;
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.close),
        ),
        Expanded(
          child: Center(
            child: BlocBuilder<ScanCubit, ScanState>(
              buildWhen: (p, c) => p.files.length != c.files.length,
              builder: (context, state) {
                if (state.files.isEmpty) return const SizedBox.shrink();
                return Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColor.warningTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 8,
                        color: AppColor.warning,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          LocaleKeys.scanSelectedStatus.tr(
                            namedArgs: {'count': '${state.files.length}'},
                          ),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColor.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        // مساحة فاضية بنفس عرض زرار الإغلاق عشان الـ pill تتوسّط
        const SizedBox(width: 48),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Preview
// ---------------------------------------------------------------------------

class _PreviewArea extends StatelessWidget {
  const _PreviewArea();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ScanCubit, ScanState>(
      builder: (context, state) {
        final file =
        state.files.isEmpty ? null : state.files[state.previewIndex];

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (file == null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.document_scanner_outlined,
                            size: 48,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            LocaleKeys.scanEmptyHint.tr(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (file.isPdf)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 64,
                            color: Colors.white70,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            file.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.memory(
                      file.bytes,
                      fit: BoxFit.contain,
                      cacheWidth: 1400,
                      gaplessPlayback: true,
                    ),
                  ),
                if (file != null && !file.isPdf)
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: _FullViewChip(
                      onTap: () => _showFullView(context, file),
                    ),
                  ),
                if (state.isPicking)
                  ColoredBox(
                    color: Colors.black.withValues(alpha: 0.4),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFullView(BuildContext context, ScanFile file) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                child: Image.memory(file.bytes, fit: BoxFit.contain),
              ),
            ),
            PositionedDirectional(
              top: 16,
              end: 16,
              child: SafeArea(
                child: IconButton.filledTonal(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullViewChip extends StatelessWidget {
  const _FullViewChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fullscreen, size: 16, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                LocaleKeys.scanFullView.tr(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Selected images strip
// ---------------------------------------------------------------------------

class _SelectedStrip extends StatelessWidget {
  const _SelectedStrip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ScanCubit, ScanState>(
      buildWhen: (p, c) =>
      p.files != c.files || p.previewIndex != c.previewIndex,
      builder: (context, state) {
        if (state.files.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.scanSelectedImages.tr(),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const _AddMoreMenu(),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.files.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => _Thumbnail(
                    file: state.files[index],
                    number: index + 1,
                    isSelected: index == state.previewIndex,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddMoreMenu extends StatelessWidget {
  const _AddMoreMenu();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    PopupMenuItem<ScanSource> item(
        ScanSource source,
        IconData icon,
        String label,
        ) {
      return PopupMenuItem(
        value: source,
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      );
    }

    return PopupMenuButton<ScanSource>(
      onSelected: (source) => context.read<ScanCubit>().add(source),
      itemBuilder: (_) => [
        item(
          ScanSource.camera,
          Icons.photo_camera_outlined,
          LocaleKeys.scanTakePhoto.tr(),
        ),
        item(
          ScanSource.gallery,
          Icons.photo_library_outlined,
          LocaleKeys.scanGallery.tr(),
        ),
        item(
          ScanSource.pdf,
          Icons.picture_as_pdf_outlined,
          LocaleKeys.uploadPdf.tr(),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 16,
              color: scheme.primary,
            ),
            const SizedBox(width: 4),
            Text(
              LocaleKeys.scanAddMore.tr(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.file,
    required this.number,
    required this.isSelected,
  });

  final ScanFile file;
  final int number;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<ScanCubit>();

    return GestureDetector(
      onTap: () => cubit.preview(number - 1),
      child: Container(
        width: 60,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? scheme.primary : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (file.isPdf)
                const Center(
                  child: Icon(
                    Icons.picture_as_pdf_outlined,
                    color: Colors.white70,
                  ),
                )
              else
                Image.memory(file.bytes, fit: BoxFit.cover, cacheWidth: 200),
              PositionedDirectional(
                bottom: 4,
                start: 4,
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 2,
                end: 2,
                child: GestureDetector(
                  onTap: () => cubit.remove(number - 1),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Capture bar + confirm
// ---------------------------------------------------------------------------

class _CaptureBar extends StatelessWidget {
  const _CaptureBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cubit = context.read<ScanCubit>();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => cubit.add(ScanSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(LocaleKeys.scanGallery.tr()),
              ),
            ),
          ),
          // زرار الغالق (بيفتح السكانر)
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => cubit.add(ScanSource.camera),
            child: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 3),
              ),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanCubit, ScanState>(
      buildWhen: (p, c) => p.files != c.files,
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: state.files.isEmpty
                ? null
                : () => _openProcessing(
              context,
              state.files,
              context.read<ScanCubit>().folderId,
            ),
            icon: const Icon(Icons.cloud_upload_outlined, size: 20),
            label: Text(LocaleKeys.scanConfirmUpload.tr()),
          ),
        );
      },
    );
  }
}
Future<void> _openProcessing(
    BuildContext context,
    List<ScanFile> files,
    String? folderId,
    ) async {
  final navigator = Navigator.of(context);
  final cubit = context.read<ScanCubit>();
  var current = files;

  while (true) {
    final uploading = current;
    // بترجع أرقام لو المستخدم اختار "شيل وكمّل"، وغير كده null
    final rejected = await navigator.push<List<int>>(
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(
          files: uploading,
          onCompleted: (context, result) {
            // بنستبدل شاشة المعالجة بشاشة المراجعة
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => ReviewScreen(
                  result: result,
                  files: uploading,
                  folderId: folderId,
                ),
              ),
            );
          },
        ),
      ),
    );
    if (rejected == null || cubit.isClosed) return;

    // من الآخر للأول، عشان الأرقام ماتتزحزحش وإحنا بنشيل
    for (final page in rejected.toSet().toList()
      ..sort((a, b) => b.compareTo(a))) {
      cubit.remove(page - 1);
    }
    current = cubit.state.files;
  }
}
