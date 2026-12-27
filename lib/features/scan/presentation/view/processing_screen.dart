import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_image.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/scan/domain/repositories/ocr_repository.dart';
import 'package:scan_project/features/scan/presentation/cubit/processing_cubit.dart';
import 'package:scan_project/features/scan/presentation/cubit/processing_state.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_components.dart';
import 'package:scan_project/features/auth/presentation/view/widgets/auth_scaffold.dart';

/// بيتنادى لما المعالجة تخلص بنجاح
typedef ProcessingCompletedCallback = void Function(
    BuildContext context,
    OcrResult result,
    );

/// شاشة Processing وFailed وRejected.
/// لو المستخدم اختار "شيل وكمّل" بترجّع أرقام الصور المرفوضة (List<int>).
class ProcessingScreen extends StatelessWidget {
  const ProcessingScreen({
    super.key,
    required this.files,
    required this.onCompleted,
  });

  final List<ScanFile> files;
  final ProcessingCompletedCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProcessingCubit(context.read<OcrRepository>(), files),
      child: _ProcessingView(files: files, onCompleted: onCompleted),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView({required this.files, required this.onCompleted});

  final List<ScanFile> files;
  final ProcessingCompletedCallback onCompleted;

  /// الشيل التلقائي للصور بس: الـ PDF فيه أكتر من صفحة، فالأرقام مش هتطابق.
  /// ولازم يفضل صورة واحدة على الأقل.
  bool _canRemove(List<int> pages) =>
      pages.isNotEmpty &&
          pages.length < files.length &&
          files.every((f) => !f.isPdf) &&
          pages.every((p) => p >= 1 && p <= files.length);

  @override
  Widget build(BuildContext context) {
    // عشان النصوص تتحدث لو اللغة اتغيرت
    context.locale;

    return BlocConsumer<ProcessingCubit, ProcessingState>(
      listenWhen: (prev, curr) =>
      prev.status != curr.status &&
          curr.status == ProcessingStatus.success,
      listener: (context, state) => onCompleted(context, state.result!),
      builder: (context, state) {
        final failed = state.status == ProcessingStatus.failure;
        final rejected = state.status == ProcessingStatus.rejected;
        final stopped = failed || rejected;

        return AuthScaffold(
          centerContent: true,
          showBack: stopped,
          headerTrailing: stopped ? null : _Percent(progress: state.progress),
          bottom: _buttons(context, state),
          child: stopped
              ? _FailedBody(
            title: !rejected
                ? LocaleKeys.processFailedTitle.tr()
                : state.rejectedPages.isEmpty
                ? LocaleKeys.processRejectedTitle.tr()
                : LocaleKeys.rejectedImages.tr(namedArgs: {
              // الأرقام من الشمال لليمين حتى في العربي
              'pages':
              '\u2066${state.rejectedPages.join(', ')}\u2069',
            }),
            subtitle: rejected
                ? LocaleKeys.errRejected.tr()
                : LocaleKeys.processFailedSubtitle.tr(),
          )
              : _ProgressBody(progress: state.progress),
        );
      },
    );
  }

  Widget _buttons(BuildContext context, ProcessingState state) {
    switch (state.status) {
      case ProcessingStatus.failure:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.read<ProcessingCubit>().start(),
            icon: const Icon(Icons.refresh, size: 20),
            label: Text(LocaleKeys.retry.tr()),
          ),
        );

      case ProcessingStatus.rejected:
        final canRemove = _canRemove(state.rejectedPages);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (canRemove) ...[
              FilledButton.icon(
                onPressed: () =>
                    Navigator.of(context).pop(state.rejectedPages),
                icon: const Icon(Icons.delete_outline, size: 20),
                label: Text(LocaleKeys.removeAndContinue.tr()),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(LocaleKeys.chooseAnotherImage.tr()),
              ),
            ] else
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(LocaleKeys.chooseAnotherImage.tr()),
              ),
          ],
        );

      case ProcessingStatus.processing:
      case ProcessingStatus.success:
        return SizedBox(
          width: double.infinity,
          child: FilledButton.tonal(
            onPressed: () => Navigator.of(context).maybePop(),
            style: FilledButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
            ),
            child: Text(LocaleKeys.cancel.tr()),
          ),
        );
    }
  }
}

class _Percent extends StatelessWidget {
  const _Percent({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${(progress * 100).round()}%',
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          Theme.of(context).brightness == Brightness.dark
              ? AppImage.scanner_dark
              : AppImage.scanner,
          width: 150,
          height: 150,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            color: scheme.primary,
            backgroundColor: scheme.outlineVariant,
          ),
        ),
        const SizedBox(height: 32),
        AuthTitle(
          centered: true,
          title: LocaleKeys.readingDocument.tr(),
          subtitle: LocaleKeys.readingSubtitle.tr(),
        ),
      ],
    );
  }
}

class _FailedBody extends StatelessWidget {
  const _FailedBody({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 110,
          height: 110,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.description_outlined,
                size: 96,
                color: scheme.onSurfaceVariant,
              ),
              PositionedDirectional(
                top: 4,
                end: 8,
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '!',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AuthTitle(centered: true, title: title, subtitle: subtitle),
      ],
    );
  }
}