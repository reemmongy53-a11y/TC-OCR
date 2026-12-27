// lib/features/library/presentation/view/edit_document_screen.dart
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_back_button.dart';
import 'package:scan_project/features/library/domain/entities/document_content.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/edit_document_cubit.dart';
import 'package:scan_project/features/scan/domain/entities/ocr_page.dart';

/// بترجّع [DocumentEntity] المعدّل لما الحفظ ينجح.
class EditDocumentScreen extends StatelessWidget {
  const EditDocumentScreen({
    super.key,
    required this.document,
    required this.content,
  });

  final DocumentEntity document;
  final DocumentContent content;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditDocumentCubit(
        context.read<LibraryRepository>(),
        document,
      ),
      child: _EditView(content: content),
    );
  }
}

class _EditView extends StatelessWidget {
  const _EditView({required this.content});

  final DocumentContent content;

  static final _arabic = RegExp(r'[\u0600-\u06FF]');

  Widget _field(BuildContext context, OcrSegment segment, {String? rowText}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: ValueKey(segment.id),
        initialValue: segment.text,
        // خلية من غير box مالهاش مكان على السيرفر نبعت له.
        readOnly: segment.id.startsWith('empty:'),
        minLines: 1,
        maxLines: 5,
        textDirection: _arabic.hasMatch(segment.text)
            ? TextDirection.rtl
            : TextDirection.ltr,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          // للخلية الفاضية: باقي كلام الصف عشان تتعرف
          helperText: rowText,
        ),
        onChanged: (value) => context
            .read<EditDocumentCubit>()
            .setText(segment.id, value, segment.text),
      ),
    );
  }

  String _rowText(List<OcrSegment> row) =>
      row.map((c) => c.text).where((t) => t.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    // ignore: unnecessary_statements
    context.locale;

    final theme = Theme.of(context);

    return BlocConsumer<EditDocumentCubit, EditDocumentState>(
      listenWhen: (p, c) => p.saved == null && c.saved != null,
      listener: (context, state) => Navigator.of(context).pop(state.saved),
      builder: (context, state) {
        final cubit = context.read<EditDocumentCubit>();
        final selected = state.folders.any((f) => f.id == state.folderId)
            ? state.folderId
            : null;

        return Scaffold(
          body: SafeArea(
            child: ResponsiveCenter(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const AppBackButton(),
                      Expanded(
                        child: Text(
                          LocaleKeys.reviewTitle.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 36),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    // Column مش ListView عشان النص المكتوب ما يضيعش مع الـ scroll.
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            initialValue: state.name,
                            decoration: InputDecoration(
                              labelText: LocaleKeys.documentName.tr(),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: cubit.setName,
                          ),
                          const SizedBox(height: 12),
                          InputDecorator(
                            decoration: InputDecoration(
                              labelText: LocaleKeys.folderLabel.tr(),
                              border: const OutlineInputBorder(),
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
                                      child: Text(folder.name),
                                    ),
                                ],
                                onChanged: cubit.setFolder,
                              ),
                            ),
                          ),
                          for (final (i, page) in content.pages.indexed) ...[
                            Padding(
                              padding:
                              const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                LocaleKeys.pageOf.tr(namedArgs: {
                                  'current': '${i + 1}',
                                  'total': '${content.pages.length}',
                                }),
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            for (final block in page.blocks)
                              if (block is OcrParagraph)
                                for (final segment in block.segments)
                                  _field(context, segment)
                              else if (block is OcrTable)
                                for (final row in block.rows)
                                  for (final cell in row)
                                    _field(
                                      context,
                                      cell,
                                      rowText: cell.text.isEmpty
                                          ? _rowText(row)
                                          : null,
                                    ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (state.errorKey != null)
                    Text(
                      state.errorKey!.tr(),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: state.saving || state.name.trim().isEmpty
                        ? null
                        : cubit.save,
                    child: Text(
                      state.saving
                          ? LocaleKeys.savingDocument.tr()
                          : LocaleKeys.saveDocument.tr(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}