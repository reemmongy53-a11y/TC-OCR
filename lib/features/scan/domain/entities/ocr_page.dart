import 'dart:typed_data';

/// مكان على صورة الصفحة، بنسب من 0 لـ 1 (مش بكسلات، عشان يشتغل مع أي مقاس صورة)
class NormalizedBox {
  const NormalizedBox(this.left, this.top, this.right, this.bottom);

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;
}

/// وحدة نص: جملة أو سطر أو خلية جدول. المراجعة بتتم على مستواها.
class OcrSegment {
  const OcrSegment({
    required this.id,
    required this.text,
    this.confidence,
    this.flagged,
    this.box,
    this.reviewed = false,
  });

  /// بيتستخدم بس لو السيرفر مابعتش [flagged]
  static const double reviewThreshold = 0.85;

  final String id;
  final String text;

  /// من 0 لـ 1. null لو الباك اند مش بيرجّعها
  final double? confidence;

  /// قرار السيرفر إن الوحدة مشكوك فيها
  final bool? flagged;

  /// مكان الجملة على الصورة. null لو الباك اند مش بيرجّعه
  final NormalizedBox? box;
  final bool reviewed;

  bool get needsReview =>
      !reviewed &&
          (flagged ?? (confidence != null && confidence! < reviewThreshold));

  OcrSegment copyWith({String? text, bool? reviewed}) => OcrSegment(
    id: id,
    text: text ?? this.text,
    confidence: confidence,
    flagged: flagged,
    box: box,
    reviewed: reviewed ?? this.reviewed,
  );
}

sealed class OcrBlock {
  const OcrBlock();
}

class OcrParagraph extends OcrBlock {
  const OcrParagraph({
    required this.segments,
    this.isRtl = false,
    this.isHeading = false,
  });

  final List<OcrSegment> segments;
  final bool isRtl;
  final bool isHeading;
}

/// أول صف هو العناوين. كل خلية وحدة نص.
class OcrTable extends OcrBlock {
  const OcrTable({required this.rows});

  final List<List<OcrSegment>> rows;
}

class OcrPage {
  const OcrPage({required this.blocks, this.signatures = const []});

  final List<OcrBlock> blocks;

  /// صور التوقيعات اللي في الصفحة
  final List<Uint8List> signatures;

  OcrPage withSignatures(List<Uint8List> images) =>
      OcrPage(blocks: blocks, signatures: images);

  Iterable<OcrSegment> get segments sync* {
    for (final block in blocks) {
      switch (block) {
        case OcrParagraph():
          yield* block.segments;
        case OcrTable():
          for (final row in block.rows) {
            yield* row;
          }
      }
    }
  }

  /// بيرجّع صفحة جديدة بعد تطبيق [transform] على كل وحدة نص
  OcrPage mapSegments(OcrSegment Function(OcrSegment) transform) {
    return OcrPage(
      signatures: signatures,
      blocks: <OcrBlock>[
        for (final block in blocks)
          switch (block) {
            OcrParagraph() => OcrParagraph(
              segments: block.segments.map(transform).toList(),
              isRtl: block.isRtl,
              isHeading: block.isHeading,
            ),
            OcrTable() => OcrTable(
              rows: [
                for (final row in block.rows) row.map(transform).toList(),
              ],
            ),
          },
      ],
    );
  }

  String get plainText => blocks.map((block) {
    return switch (block) {
      OcrParagraph() => block.segments.map((s) => s.text).join(' '),
      OcrTable() => block.rows
          .map((row) => row.map((s) => s.text).join('\t'))
          .join('\n'),
    };
  }).join('\n\n');
}