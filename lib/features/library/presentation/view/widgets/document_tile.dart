import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/utils/formatters.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/presentation/view/widgets/delete_document_button.dart';

class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.document,
    required this.onTap,
  });

  final DocumentEntity document;
  final VoidCallback onTap;

  IconData get _icon => switch (document.kind) {
    DocumentKind.invoice => Icons.receipt_long_outlined,
    DocumentKind.customs => Icons.local_shipping_outlined,
    DocumentKind.receipt => Icons.receipt_outlined,
    DocumentKind.other => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.locale.languageCode;

    final amount = document.amount;
    final subtitle = [
      Formatters.date(document.date, language),
      if (amount != null) Formatters.money(amount, document.currency, language),
    ].join(' · ');

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_icon, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [document.reference, document.title]
                          .where((part) => part.isNotEmpty)
                          .join(' — '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // بتتقلب لوحدها في RTL
              DeleteDocumentButton(documentId: document.id, popAfterDelete: false)
            ],
          ),
        ),
      ),
    );
  }
}
