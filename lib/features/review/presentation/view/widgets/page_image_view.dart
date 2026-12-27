import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

/// تاب Image: صورة الصفحة مع تكبير بالإصبعين وأزرار + و-.
class PageImageView extends StatefulWidget {
  const PageImageView({super.key, required this.file});

  final ScanFile? file;

  @override
  State<PageImageView> createState() => _PageImageViewState();
}

class _PageImageViewState extends State<PageImageView> {
  static const double _minScale = 1;
  static const double _maxScale = 5;

  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _zoomBy(double step) {
    final current = _controller.value.getMaxScaleOnAxis();
    final next = (current + step).clamp(_minScale, _maxScale).toDouble();
    _controller.value = Matrix4.diagonal3Values(next, next, 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final file = widget.file;

    final container = BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
    );

    // PDF أو مفيش ملف مقابل للصفحة دي
    if (file == null || file.isPdf) {
      return Container(
        height: 240,
        decoration: container,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_not_supported_outlined,
                size: 40, color: scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              LocaleKeys.noImagePreview.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 380,
      decoration: container,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: _minScale,
              maxScale: _maxScale,
              child: Center(
                child: Image.memory(file.bytes, fit: BoxFit.contain),
              ),
            ),
          ),
          PositionedDirectional(
            top: 10,
            start: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                LocaleKeys.zoomHint.tr(),
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 10,
            end: 10,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  final percent =
                  (_controller.value.getMaxScaleOnAxis() * 100).round();
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _zoomBy(-0.5),
                        icon: const Icon(Icons.remove, size: 18),
                      ),
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _zoomBy(0.5),
                        icon: const Icon(Icons.add, size: 18),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
