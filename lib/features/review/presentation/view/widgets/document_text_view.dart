import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';

final _arabicLetters = RegExp(r'[\u0621-\u064A]');
final _latinLetters = RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]');

/// بيعرض صفحة المستند: فقرات وجداول وتحتهم التوقيعات.
/// أي جملة أو خلية بتتضغط، والمحتاجة مراجعة مظللة.
class DocumentTextView extends StatelessWidget {
  const DocumentTextView({
    super.key,
    required this.page,
    required this.onSegmentTap,
  });

  final OcrPage page;
  final ValueChanged<OcrSegment> onSegmentTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final block in page.blocks) ...[
            switch (block) {
              OcrParagraph() =>
                  _ParagraphView(paragraph: block, onSegmentTap: onSegmentTap),
              OcrTable() =>
                  _TableView(table: block, onSegmentTap: onSegmentTap),
            },
            const SizedBox(height: 12),
          ],
          if (page.signatures.isNotEmpty)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final image in page.signatures)
                  Container(
                    padding: const EdgeInsets.all(8),
                    // خلفية بيضا عشان الحبر يبان في الدارك مود
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Image.memory(
                      image,
                      width: 140,
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ParagraphView extends StatefulWidget {
  const _ParagraphView({required this.paragraph, required this.onSegmentTap});

  final OcrParagraph paragraph;
  final ValueChanged<OcrSegment> onSegmentTap;

  @override
  State<_ParagraphView> createState() => _ParagraphViewState();
}

class _ParagraphViewState extends State<_ParagraphView> {
  // الـ recognizers لازم تتعمل لها dispose، فبنحتفظ بيهم هنا
  final List<TapGestureRecognizer> _recognizers = [];

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  TapGestureRecognizer _recognizerFor(OcrSegment segment) {
    final recognizer = TapGestureRecognizer()
      ..onTap = () => widget.onSegmentTap(segment);
    _recognizers.add(recognizer);
    return recognizer;
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();

    final theme = Theme.of(context);
    final paragraph = widget.paragraph;

    final style = paragraph.isHeading
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium?.copyWith(height: 1.6);

    const flaggedStyle = TextStyle(
      backgroundColor: AppColor.warningTint,
      color: AppColor.black,
      fontWeight: FontWeight.w600,
    );

    return Text.rich(
      TextSpan(
        children: [
          for (final segment in paragraph.segments) ...[
            TextSpan(
              text: segment.text,
              style: segment.needsReview ? flaggedStyle : null,
              recognizer: _recognizerFor(segment),
            ),
            const TextSpan(text: ' '),
          ],
        ],
      ),
      style: style,
      // الفقرة العربي RTL والإنجليزي LTR بغض النظر عن لغة التطبيق
      textDirection: paragraph.isRtl ? TextDirection.rtl : TextDirection.ltr,
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView({required this.table, required this.onSegmentTap});

  final OcrTable table;
  final ValueChanged<OcrSegment> onSegmentTap;

  /// الجدول RTL لو الخلايا العربي أكتر من اللاتيني. الأرقام مش بتتحسب.
  bool get _isRtl {
    var arabic = 0;
    var latin = 0;
    for (final row in table.rows) {
      for (final cell in row) {
        if (_arabicLetters.hasMatch(cell.text)) {
          arabic++;
        } else if (_latinLetters.hasMatch(cell.text)) {
          latin++;
        }
      }
    }
    return arabic > 0 && arabic >= latin;
  }

  /// خلية من غير مكان على السيرفر، أو فاضية في مستند محفوظ: ما تتضغطش.
  bool _canTap(OcrSegment cell) {
    if (cell.id.startsWith('empty:')) return false;
    return !(cell.id.startsWith('add:') &&
        cell.reviewed &&
        cell.text.isEmpty);
  }

  Widget _cell(BuildContext context, OcrSegment cell, int row, bool isRtl) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (cell.needsReview) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: _FlaggedCell(segment: cell, onTap: () => onSegmentTap(cell)),
      );
    }

    final text = Text(
      cell.text,
      // اتجاه الكلام نفسه حسب محتواه، عشان "$ 400" ماتتقلبش "400 $"
      textDirection: _arabicLetters.hasMatch(cell.text)
          ? TextDirection.rtl
          : TextDirection.ltr,
      textAlign: isRtl ? TextAlign.right : TextAlign.left,
      style: row == 0
          ? theme.textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: scheme.onSurfaceVariant,
      )
          : theme.textTheme.bodySmall,
    );

    if (!_canTap(cell)) return text;

    return InkWell(
      onTap: () => onSegmentTap(cell),
      borderRadius: BorderRadius.circular(4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: cell.text.isEmpty
            ? Icon(Icons.add, size: 18, color: scheme.primary)
            : text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRtl = _isRtl;

    // الـ Directionality بيحدد ترتيب الأعمدة بغض النظر عن لغة التطبيق
    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Table(
        defaultColumnWidth: const FlexColumnWidth(1),
        columnWidths: const {0: FlexColumnWidth(2)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: scheme.outlineVariant),
        ),
        children: [
          for (var r = 0; r < table.rows.length; r++)
            TableRow(
              children: [
                for (final cell in table.rows[r])
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Builder(
                      // context من جوه الـ Directionality
                      builder: (context) => _cell(context, cell, r, isRtl),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _FlaggedCell extends StatelessWidget {
  const _FlaggedCell({required this.segment, required this.onTap});

  final OcrSegment segment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.warningTint,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        borderRadius: BorderRadius.circular(4),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          child: Text(
            segment.text,
            textDirection: _arabicLetters.hasMatch(segment.text)
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColor.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}