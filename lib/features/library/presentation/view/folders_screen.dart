import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/responsive/responsive_center.dart';
import 'package:scan_project/core/widgets/app_brand_header.dart';
import 'package:scan_project/core/widgets/empty_state.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/folders_cubit.dart';
import 'package:scan_project/features/library/presentation/cubit/folders_state.dart';
import 'package:scan_project/features/library/presentation/view/folder_details_screen.dart';
import 'package:scan_project/features/library/presentation/view/widgets/delete_document_button.dart';
import 'package:scan_project/features/library/presentation/view/widgets/folder_card.dart';
import 'package:scan_project/features/library/presentation/view/widgets/new_folder_sheet.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FoldersCubit(context.read<LibraryRepository>()),
      child: const _FoldersView(),
    );
  }
}

class _FoldersView extends StatelessWidget {
  const _FoldersView();

  @override
  Widget build(BuildContext context) {
    // بيخلي الشاشة تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surface,
      child: SafeArea(
        bottom: false,
        child: ResponsiveCenter(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const AppBrandHeader(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.foldersTitle.tr(),
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  // minimumSize صريح: الثيم بيفرض عرض لا نهائي على الأزرار
                  FilledButton.icon(
                    onPressed: () => showNewFolderSheet(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(LocaleKeys.newFolder.tr()),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Expanded(child: _FoldersBody()),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoldersBody extends StatelessWidget {
  const _FoldersBody();

  @override
  Widget build(BuildContext context) {
    // بيخلي نص "24 مستند" ورسائل الحالات تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    return BlocBuilder<FoldersCubit, FoldersState>(
      builder: (context, state) {
        if (state.status == FoldersStatus.loading && state.folders.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == FoldersStatus.failure) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: LocaleKeys.loadFailed.tr(),
            actionLabel: LocaleKeys.retry.tr(),
            onAction: () => context.read<FoldersCubit>().load(),
          );
        }

        if (state.folders.isEmpty) {
          return EmptyState(
            icon: Icons.folder_off_outlined,
            title: LocaleKeys.noFolders.tr(),
            subtitle: LocaleKeys.noFoldersHint.tr(),
          );
        }

        // Wrap بدل GridView: ارتفاع الكارت بيتحدد من محتواه، فمفيش overflow مع الخط الكبير
        return LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final columns = constraints.maxWidth >= 520 ? 3 : 2;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final folder in state.folders)
                    SizedBox(
                      width: width,
                      child: FolderCard(
                        folder: folder,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            settings: const RouteSettings(name: DeleteDocumentButton.folderRoute),
                            builder: (_) =>
                                FolderDetailsScreen(folder: folder),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}