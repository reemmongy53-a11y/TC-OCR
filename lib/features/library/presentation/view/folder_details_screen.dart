import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_back_button.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';
import 'package:scan_project/core/widgets/app_search_field.dart';
import 'package:scan_project/features/scan/presentation/cubit/scan_cubit.dart';
import 'package:scan_project/features/scan/presentation/scan_launcher.dart';
import 'package:scan_project/features/library/domain/entities/folder_entity.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_cubit.dart';
import 'package:scan_project/features/library/presentation/view/widgets/delete_document_button.dart';
import 'package:scan_project/features/library/presentation/view/widgets/documents_list_view.dart';

/// شاشة Inside Folder: مستندات مجلد معين، مع بحث ومسح المجلد وزرار Scan Here.
class FolderDetailsScreen extends StatelessWidget {
  const FolderDetailsScreen({super.key, required this.folder});

  final FolderEntity folder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DocumentsCubit(
        context.read<LibraryRepository>(),
        folderId: folder.id,
      ),
      child: _FolderDetailsView(folder: folder),
    );
  }
}

class _FolderDetailsView extends StatelessWidget {
  const _FolderDetailsView({required this.folder});

  final FolderEntity folder;

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const AppBrandHeader(trailing: AppBackButton()),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          folder.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          LocaleKeys.folderItemsCount.tr(
                            namedArgs: {'count': '${folder.documentCount}'},
                          ),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  DeleteFolderButton(folderId: folder.id),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => ScanLauncher.start(
                      context,
                      ScanSource.camera,
                      folderId: folder.id,
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    icon: const Icon(Icons.document_scanner_outlined, size: 18),
                    label: Text(LocaleKeys.scanHere.tr()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppSearchField(
                hint: LocaleKeys.folderSearchHint
                    .tr(namedArgs: {'name': folder.name}),
                onChanged: (value) =>
                    context.read<DocumentsCubit>().setQuery(value),
              ),
              const SizedBox(height: 12),
              const Expanded(
                child: DocumentsListView(emptyTitleKey: LocaleKeys.folderEmpty),
              ),
            ],
          ),
        ),
      ),
    );
  }
}