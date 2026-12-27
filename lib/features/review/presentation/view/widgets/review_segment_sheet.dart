import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';
import 'package:scan_project/features/review/presentation/cubit/review_cubit.dart';

/// لو [startSegmentId] جملة محتاجة مراجعة (أو null): بنعدّي على المشكوك فيه
/// واحدة واحدة. ولو جملة تانية: بتتفتح لوحدها للتعديل.
Future<void> showReviewSegmentSheet(
    BuildContext context, {
      required List<ScanFile> files,
      String? startSegmentId,
    }) {
  final cubit = context.read<ReviewCubit>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _ReviewSegmentSheet(files: files, startSegmentId: startSegmentId),
    ),
  );
}

class _ReviewSegmentSheet extends StatefulWidget {
  const _ReviewSegmentSheet({required this.files, this.startSegmentId});

  final List<ScanFile> files;
  final String? startSegmentId;

  @override
  State<_ReviewSegmentSheet> createState() => _ReviewSegmentSheetState();
}

class _ReviewSegmentSheetState extends State<_ReviewSegmentSheet> {
  late final List<({int page, OcrSegment segment})> _queue;
  late final TextEditingController _controller;
  int _index = 0;

  /// تعديل جملة واحدة (مش ضمن المشكوك فيه)
  bool _single = false;

  /// خلية فاضية بيضيف فيها المستخدم قيمة
  bool get _isAdd => widget.startSegmentId?.startsWith('add:') ?? false;

  /// باقي كلام الصف، عشان المستخدم يعرف هو بيكتب في أنهي صف
  String _rowText = '';

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ReviewCubit>();
    final startId = widget.startSegmentId;
    final flagged = cubit.state.flaggedSegments;
    final start = startId == null
        ? 0
        : flagged.indexWhere((item) => item.segment.id == startId);

    if (start >= 0) {
      _queue = flagged;
      _index = start;
    } else {
      _single = true;
      _queue = [];
      for (final (p, page) in cubit.state.pages.indexed) {
        for (final segment in page.segments) {
          if (segment.id == startId) {
            _queue.add((page: p, segment: segment));
          }
        }
        for (final table in page.blocks.whereType<OcrTable>()) {
          for (final row in table.rows) {
            if (row.any((c) => c.id == startId)) {
              _rowText = row
                  .map((c) => c.text)
                  .where((t) => t.isNotEmpty)
                  .join(' · ');
            }
          }
        }
      }
    }

    _controller = TextEditingController(
      text: _queue.isEmpty ? '' : _queue[_index].segment.text,
    );

    // بعد أول فريم (مينفعش نعدّل الـ Cubit أثناء البناء)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_queue.isEmpty) {
        Navigator.of(context).pop();
      } else {
        cubit.goToPage(_queue[_index].page);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index >= _queue.length) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index = index;
      _controller.text = _queue[index].segment.text;
    });
    context.read<ReviewCubit>().goToPage(_queue[index].page);
  }

  void _confirm() {
    final item = _queue[_index];
    final text = _controller.text.trim();
    // تعديل اختياري من غير أي تغيير: مانبعتش حاجة للسيرفر
    final unchanged = _single && text == item.segment.text.trim();
    if (!unchanged) {
      context.read<ReviewCubit>().confirmSegment(item.segment.id, text);
    }
    _goTo(_index + 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_queue.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = _queue[_index];
    final file =
    item.page < widget.files.length ? widget.files[item.page] : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.reviewWord.tr(),
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              if (!_single)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    LocaleKeys.wordProgress.tr(
                      namedArgs: {
                        'current': '${_index + 1}',
                        'total': '${_queue.length}',
                      },
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isAdd)
            Text(_rowText, style: theme.textTheme.bodyMedium)
          else ...[
            Text(
              LocaleKeys.scannedCrop.tr(),
              style: theme.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            _SegmentCrop(
              // key عشان صورة الجملة اللي فاتت ماتفضلش ظاهرة
              key: ValueKey(item.segment.id),
              image: context.read<ReviewCubit>().crop(item.segment.id),
              file: file,
              box: item.segment.box,
            ),
          ],
          const SizedBox(height: 16),
          // حقل متعدد الأسطر لأن المراجعة على مستوى الجملة
          AppTextField(
            label: LocaleKeys.extractedText.tr(),
            controller: _controller,
            minLines: 2,
            maxLines: 5,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: 20),
    FilledButton(
    onPressed: _confirm,
    child: Text(LocaleKeys.confirmNext.tr()),
    ),
    const SizedBox(height: 10),
    Row(
    children: [
    Expanded(
    child: OutlinedButton(
    onPressed: () => _goTo(_index + 1),
    style: OutlinedButton.styleFrom(
    minimumSize: const Size(0, 44),
    foregroundColor: scheme.onSurface,
    side: BorderSide(color: scheme.outlineVariant),
    ),
    child: Text(
    _single ? LocaleKeys.cancel.tr() : LocaleKeys.skip.tr(),
    ),
    ),
    ),
    if (_single && item.segment.text.isNotEmpty) ...[
    const SizedBox(width: 10),
    Expanded(
    child: OutlinedButton.icon(
    onPressed: () {
    // المسح = نص فاضي بيتبعت وقت الحفظ
    context
        .read<ReviewCubit>()
        .confirmSegment(item.segment.id, '');
    Navigator.of(context).pop();
    },
    style: OutlinedButton.styleFrom(
    minimumSize: const Size(0, 44),
    foregroundColor: scheme.error,
    side: BorderSide(color: scheme.error.withValues(alpha: 0.4)),
    ),
    icon: const Icon(Icons.delete_outline, size: 18),
    label: Text(LocaleKeys.deleteText.tr()),
    ),
    ),
    ],
    ],
    ),
  ]
    ),

        );
  }
}

/// صورة الجملة من السيرفر. ولو مفيش، بنقصها من الملف حسب الـ box.
class _SegmentCrop extends StatelessWidget {
  const _SegmentCrop({
    super.key,
    required this.image,
    required this.file,
    required this.box,
  });

  final Future<Uint8List?> image;
  final ScanFile? file;
  final NormalizedBox? box;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 110,
      width: double.infinity,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: FutureBuilder<Uint8List?>(
        future: image,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const CircularProgressIndicator();
          }

          final server = snapshot.data;
          if (server != null) {
            return Image.memory(server, fit: BoxFit.contain);
          }

          final original = file;
          final region = box;
          if (original == null || original.isPdf || region == null) {
            return Icon(
              Icons.image_not_supported_outlined,
              color: scheme.onSurfaceVariant,
            );
          }
          return _crop(original.bytes, region);
        },
      ),
    );
  }

  Widget _crop(Uint8List bytes, NormalizedBox region) {
    final w = region.width.clamp(0.01, 1.0).toDouble();
    final h = region.height.clamp(0.01, 1.0).toDouble();

    // Align بيعرض الجزء المطلوب بس من الصورة. الحساب بيحوّل (left, top) لـ alignment.
    final alignX =
    w >= 1 ? 0.0 : ((region.left / (1 - w)) * 2 - 1).clamp(-1.0, 1.0);
    final alignY =
    h >= 1 ? 0.0 : ((region.top / (1 - h)) * 2 - 1).clamp(-1.0, 1.0);

    return Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.contain,
        child: ClipRect(
          child: Align(
            alignment: Alignment(alignX.toDouble(), alignY.toDouble()),
            widthFactor: w,
            heightFactor: h,
            child: Image.memory(bytes),
          ),
        ),
      ),
    );
  }
}