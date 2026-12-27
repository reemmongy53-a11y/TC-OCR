// lib/features/library/presentation/view/document_details_screen.dart
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/utils/formatters.dart';
import 'package:scan_project/core/widgets/app_back_button.dart';
import 'package:scan_project/core/widgets/empty_state.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/document_details_cubit.dart';
import 'package:scan_project/features/library/presentation/view/edit_document_screen.dart';
import 'package:scan_project/features/library/presentation/view/widgets/delete_document_button.dart';
import 'package:scan_project/features/library/presentation/view/widgets/export_sheet.dart';
import 'package:scan_project/features/review/presentation/view/widgets/document_text_view.dart';
import 'package:scan_project/features/review/presentation/view/widgets/page_image_view.dart';
import 'package:scan_project/features/scan/domain/entities/scan_file.dart';

class DocumentDetailsScreen extends StatelessWidget {
  const DocumentDetailsScreen({super.key, required this.document});

  final DocumentEntity document;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentDetailsCubit(
        context.read<LibraryRepository>(),
        document,
      ),
      child: const _DetailsView(),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView();

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<DocumentDetailsCubit>();
    final document = cubit.document;
    final language = context.locale.languageCode;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 720,
          child: BlocBuilder<DocumentDetailsCubit, DocumentDetailsState>(
            builder: (context, state) {
              final content = state.content;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const AppBackButton(),
                      Expanded(
                        child: Text(
                          LocaleKeys.documentDetails.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: content == null
                            ? null
                            : () async {
                          final navigator = Navigator.of(context);
                          final updated =
                          await navigator.push<DocumentEntity>(
                            MaterialPageRoute(
                              builder: (_) => EditDocumentScreen(
                                document: document,
                                content: content,
                              ),
                            ),
                          );
                          // بنفتح التفاصيل من جديد بالبيانات المعدّلة.
                          if (updated == null || !navigator.mounted) {
                            return;
                          }
                          navigator.pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => DocumentDetailsScreen(
                                document: updated,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    document.title,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: AppColor.success,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          [
                            Formatters.date(document.date, language),
                            state.folderName ?? LocaleKeys.noFolder.tr(),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (state.loading)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (content == null || content.pages.isEmpty)
                    Expanded(
                      child: EmptyState(
                        icon: Icons.cloud_off_outlined,
                        title: LocaleKeys.loadFailed.tr(),
                        actionLabel: LocaleKeys.retry.tr(),
                        onAction: cubit.load,
                      ),
                    )
                  else ...[
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(
                            value: 0,
                            label: Text(LocaleKeys.tabText.tr()),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text(LocaleKeys.tabImage.tr()),
                          ),
                        ],
                        selected: {_tab},
                        onSelectionChanged: (value) =>
                            setState(() => _tab = value.first),
                      ),
                      if (content.pages.length > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: state.pageIndex > 0
                                  ? () => cubit.goToPage(state.pageIndex - 1)
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Text(
                              LocaleKeys.pageOf.tr(namedArgs: {
                                'current': '${state.pageIndex + 1}',
                                'total': '${content.pages.length}',
                              }),
                            ),
                            IconButton(
                              onPressed:
                              state.pageIndex < content.pages.length - 1
                                  ? () => cubit.goToPage(state.pageIndex + 1)
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                      // مسح المستند تحت أرقام الصفحات
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: DeleteDocumentButton(
                          documentId: document.id,
                          labeled: true,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _tab == 0
                              ? DocumentTextView(
                            page: content.pages[state.pageIndex],
                            onSegmentTap: (_) {},
                          )
                              : _PageImage(
                            key: ValueKey(state.pageIndex),
                            image: cubit.image(
                              content.pageNumbers[state.pageIndex],
                            ),
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => showExportSheet(context, document),
                        icon: const Icon(Icons.ios_share),
                        label: Text(LocaleKeys.exportDocument.tr()),
                      ),
                      const SizedBox(height: 16),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PageImage extends StatelessWidget {
  const _PageImage({super.key, required this.image});

  final Future<Uint8List?> image;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: image,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final bytes = snapshot.data;
        return PageImageView(
          file: bytes == null
              ? null
              : ScanFile(name: 'page', bytes: bytes, type: ScanFileType.image),
        );
      },
    );
  }
}