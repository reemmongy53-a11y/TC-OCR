import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_back_button.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/view/widgets/new_folder_sheet.dart';
import 'package:scan_project/features/review/presentation/cubit/review_cubit.dart';
import 'package:scan_project/features/review/presentation/cubit/review_state.dart';
import 'package:scan_project/features/review/presentation/view/save_success_screen.dart';
import 'package:scan_project/features/review/presentation/view/widgets/document_text_view.dart';
import 'package:scan_project/features/review/presentation/view/widgets/page_image_view.dart';
import 'package:scan_project/features/review/presentation/view/widgets/review_segment_sheet.dart';
import 'package:scan_project/features/review/presentation/view/widgets/add_text_button.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({
    super.key,
    required this.result,
    required this.files,
    this.folderId,
  });

  final OcrResult result;

  /// الملفات الأصلية (لتاب Image وقص الكلمات). الصفحة رقم i = الملف رقم i.
  final List<ScanFile> files;
  final String? folderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReviewCubit(
        repository: context.read<LibraryRepository>(),
        result: result,
        folderId: folderId,
      ),
      child: _ReviewView(files: files),
    );
  }
}

class _ReviewView extends StatefulWidget {
  const _ReviewView({required this.files});

  final List<ScanFile> files;

  @override
  State<_ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<_ReviewView> {
  int _tab = 0;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: context.read<ReviewCubit>().state.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  ScanFile? _fileFor(int page) =>
      page < widget.files.length ? widget.files[page] : null;

  /// التصحيح إجباري: طول ما فيه جمل مشكوك فيها بنفتح المراجعة بدل الحفظ.
  void _onSave() {
    final cubit = context.read<ReviewCubit>();
    if (cubit.state.flaggedCount == 0) {
      cubit.save();
    } else {
      showReviewSegmentSheet(context, files: widget.files);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unnecessary_statements
    context.locale;

    return BlocListener<ReviewCubit, ReviewState>(
      listenWhen: (prev, curr) =>
      prev.savedDocument == null && curr.savedDocument != null,
      listener: (context, state) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => SaveSuccessScreen(document: state.savedDocument!),
          ),
        );
      },
      child: Scaffold(
        body: SafeArea(
          child: ResponsiveCenter(
            maxWidth: 720,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                const _Header(),
                const SizedBox(height: 12),
                _TabSwitch(
                  index: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 12),
                const _PageNav(),
                _ReviewBanner(files: widget.files),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocBuilder<ReviewCubit, ReviewState>(
                          buildWhen: (p, c) =>
                          p.pages != c.pages || p.pageIndex != c.pageIndex,
                          builder: (context, state) {
                            if (_tab == 0) {
                              return DocumentTextView(
                                page: state.pages[state.pageIndex],
                                onSegmentTap: (word) => showReviewSegmentSheet(
                                  context,
                                  files: widget.files,
                                  startSegmentId: word.id,
                                ),
                              );
                            }
                            return PageImageView(
                              // key: بيرجّع التكبير لـ 100% لما الصفحة تتغير
                              key: ValueKey(state.pageIndex),
                              file: _fileFor(state.pageIndex),
                            );
                          },
                        ),
                        if (_tab == 0) const AddTextButton(),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: LocaleKeys.documentName.tr(),
                          controller: _nameController,
                          textInputAction: TextInputAction.done,
                          onChanged: (value) =>
                              context.read<ReviewCubit>().setName(value),
                        ),
                        const SizedBox(height: 12),
                        const _FolderField(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _SaveBar(onSave: _onSave),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppBackButton(),
        Expanded(
          child: Text(
            LocaleKeys.reviewTitle.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        // نفس عرض زرار الرجوع عشان العنوان يتوسّط
        const SizedBox(width: 36),
      ],
    );
  }
}

class _TabSwitch extends StatelessWidget {
  const _TabSwitch({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget tab(int i, String label) {
      final selected = index == i;
      return Expanded(
        child: Material(
          color: selected ? scheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => onChanged(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          tab(0, LocaleKeys.tabText.tr()),
          tab(1, LocaleKeys.tabImage.tr()),
        ],
      ),
    );
  }
}

class _PageNav extends StatelessWidget {
  const _PageNav();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewCubit, ReviewState>(
      buildWhen: (p, c) => p.pageIndex != c.pageIndex,
      builder: (context, state) {
        final total = state.pages.length;
        if (total <= 1) return const SizedBox.shrink();

        final cubit = context.read<ReviewCubit>();
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الأيقونات بتتقلب لوحدها في RTL
              IconButton(
                onPressed: state.pageIndex > 0
                    ? () => cubit.goToPage(state.pageIndex - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                LocaleKeys.pageOf.tr(
                  namedArgs: {
                    'current': '${state.pageIndex + 1}',
                    'total': '$total',
                  },
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: state.pageIndex < total - 1
                    ? () => cubit.goToPage(state.pageIndex + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// شريط التنبيه: "N كلمات تحتاج مراجعة" أو "كل الكلمات اتراجعت".
/// لو الباك اند مش بيرجّع ثقة الكلمات مبيظهرش خالص.
class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner({required this.files});

  final List<ScanFile> files;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReviewCubit, ReviewState>(
      buildWhen: (p, c) => p.pages != c.pages,
      builder: (context, state) {
        final flagged = state.flaggedCount;

        if (flagged > 0) {
          return _Banner(
            background: AppColor.warningTint,
            foreground: AppColor.warning,
            icon: Icons.warning_amber_rounded,
            text: (flagged == 1
                ? LocaleKeys.wordNeedsReview
                : LocaleKeys.wordsNeedReview)
                .tr(namedArgs: {'count': '$flagged'}),
            actionLabel: LocaleKeys.nextLabel.tr(),
            onAction: () => showReviewSegmentSheet(context, files: files),
          );
        }

        if (state.initialFlagged > 0) {
          return _Banner(
            background: AppColor.successTint,
            foreground: AppColor.success,
            icon: Icons.check_circle_outline,
            text: LocaleKeys.allWordsReviewed.tr(),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
          if (actionLabel != null)
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onAction,
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColor.black,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FolderField extends StatelessWidget {
  const _FolderField();

  void _openNewFolderSheet(BuildContext context) {
    final cubit = context.read<ReviewCubit>();
    showCreateFolderSheet(
      context,
      existingNames: [for (final f in cubit.state.folders) f.name],
      onCreate: cubit.createFolder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fill = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColor.grey.withValues(alpha: 0.45);

    return BlocBuilder<ReviewCubit, ReviewState>(
      buildWhen: (p, c) => p.folderId != c.folderId || p.folders != c.folders,
      builder: (context, state) {
        // لو المجلد لسه ماتحملش في القايمة، نعرض "بدون مجلد" بدل ما نرمي خطأ
        final selected = state.folders.any((f) => f.id == state.folderId)
            ? state.folderId
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    LocaleKeys.folderLabel.tr(),
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openNewFolderSheet(context),
                  // الثيم ممكن يفرض مقاس كبير على الأزرار جوه Row
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 36),
                  ),
                  icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                  label: Text(LocaleKeys.newFolder.tr()),
                ),
              ],
            ),
            const SizedBox(height: 6),
            InputDecorator(
              decoration: InputDecoration(
                filled: true,
                fillColor: fill,
                prefixIcon: const Icon(Icons.folder_outlined, size: 20),
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: selected,
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(LocaleKeys.noFolder.tr()),
                    ),
                    for (final folder in state.folders)
                      DropdownMenuItem<String?>(
                        value: folder.id,
                        child: Text(
                          folder.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      context.read<ReviewCubit>().setFolder(value),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<ReviewCubit, ReviewState>(
      buildWhen: (p, c) =>
      p.saveStatus != c.saveStatus ||
          p.saveErrorKey != c.saveErrorKey ||
          p.name != c.name,
      builder: (context, state) {
        final saving = state.saveStatus == ReviewSaveStatus.saving;
        final canSave = state.name.trim().isNotEmpty && !saving;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.saveStatus == ReviewSaveStatus.failure)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        size: 18, color: scheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.saveFailed.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: scheme.onErrorContainer,
                            ),
                          ),
                          Text(
                            (state.saveErrorKey ?? LocaleKeys.errUnknown).tr(),
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onErrorContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.read<ReviewCubit>().save(),
                      child: Text(LocaleKeys.retry.tr()),
                    ),
                  ],
                ),
              ),
            FilledButton(
              onPressed: canSave ? onSave : null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: scheme.primary.withValues(alpha: 0.5),
                disabledForegroundColor: Colors.white,
              ),
              child: saving
                  ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(LocaleKeys.savingDocument.tr()),
                ],
              )
                  : Text(LocaleKeys.saveDocument.tr()),
            ),
          ],
        );
      },
    );
  }
}