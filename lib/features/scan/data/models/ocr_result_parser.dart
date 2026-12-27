import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_progress.dart';

/// بيحوّل رد review/ و tables/ لـ OcrResult.
/// الـ id بتاع كل وحدة:
/// "صفحة:أرقام الـ blocks" لسطر موجود،
/// "add:صفحة:box" لخلية فاضية ينفع نضيف فيها،
/// "empty:..." لخلية فاضية من غير box.
class OcrResultParser {
  OcrResultParser._();

  static final _arabic = RegExp(r'[\u0600-\u06FF]');

  static OcrResult parse(
      String documentId,
      Map<String, dynamic> review,
      List<dynamic> tables,
      ) {
    return OcrResult(
      documentId: documentId,
      suggestedName: review['title'] as String? ?? '',
      pages: [
        for (final page in review['pages'] as List<dynamic>)
          _page(page as Map<String, dynamic>, tables),
      ],
    );
  }

  static OcrPage _page(Map<String, dynamic> page, List<dynamic> tables) {
    final number = page['number'] as int;
    final blocks = <int, Map<String, dynamic>>{
      for (final b in page['blocks'] as List<dynamic>)
        (b as Map<String, dynamic>)['index'] as int: b,
    };

    final inTables = <int>{};
    // الجدول بيتحط مكان أول سطر فيه، مش في آخر الصفحة.
    final tableAt = <int, OcrTable>{};
    final looseTables = <OcrTable>[];

    for (final table in tables.cast<Map<String, dynamic>>()) {
      if (table['page'] != number) continue;
      final used = <int>{};
      final rows = <List<OcrSegment>>[];

      for (final (r, row) in (table['rows'] as List<dynamic>).indexed) {
        rows.add([
          for (final (c, cell) in (row as List<dynamic>).indexed)
            _cell(cell as Map<String, dynamic>, number, '$r-$c', blocks, used),
        ]);
      }

      inTables.addAll(used);
      if (used.isEmpty) {
        looseTables.add(OcrTable(rows: rows));
      } else {
        tableAt[used.reduce((a, b) => a < b ? a : b)] = OcrTable(rows: rows);
      }
    }

    final content = <OcrBlock>[];
    for (final entry in blocks.entries) {
      final table = tableAt[entry.key];
      if (table != null) content.add(table);
      if (inTables.contains(entry.key)) continue;

      final block = entry.value;
      final text = block['text'] as String;

      // كل سطر لوحده، عشان العناوين والقوايم ما تتلزقش في بعض.
      content.add(OcrParagraph(
        isRtl: _arabic.hasMatch(text),
        segments: [
          OcrSegment(
            id: '$number:${entry.key}',
            text: text,
            confidence: (block['score'] as num?)?.toDouble(),
            flagged: (block['flag'] ?? 'ok') != 'ok',
            reviewed: (block['review'] ?? 'none') != 'none',
          ),
        ],
      ));
    }

    return OcrPage(blocks: [...content, ...looseTables]);
  }

  static OcrSegment _cell(
      Map<String, dynamic> cell,
      int page,
      String position,
      Map<int, Map<String, dynamic>> blocks,
      Set<int> used,
      ) {
    final indices = (cell['blocks'] as List<dynamic>).cast<int>();
    used.addAll(indices);

    final reviewed = indices.isNotEmpty &&
        indices.every((i) => (blocks[i]?['review'] ?? 'none') != 'none');

    final String id;
    final box = cell['box'];
    if (indices.isNotEmpty) {
      id = '$page:${indices.join(',')}';
    } else if (box is List && box.length == 4) {
      id = 'add:$page:${box.join(',')}';
    } else {
      id = 'empty:$page:$position';
    }

    return OcrSegment(
      id: id,
      text: cell['text'] as String,
      // الخلية الفاضية مش إجبارية.
      flagged: indices.isNotEmpty && cell['guessed'] == true,
      reviewed: reviewed,
    );
  }
}