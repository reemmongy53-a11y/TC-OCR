import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/widgets/empty_state.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_cubit.dart';
import 'package:scan_project/features/library/presentation/cubit/documents_state.dart';
import 'package:scan_project/features/library/presentation/view/document_details_screen.dart';
import 'package:scan_project/features/library/presentation/view/widgets/document_tile.dart';

/// للشاشات اللي لسه مش مبنية
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(LocaleKeys.comingSoon.tr()),
      ),
    );
}

/// قائمة المستندات بحالاتها (تحميل / خطأ / فاضية / نتايج). بتتبع DocumentsCubit.
class DocumentsListView extends StatelessWidget {
  const DocumentsListView({super.key, this.emptyTitleKey});

  /// عنوان الحالة الفاضية (الافتراضي "لا توجد مستندات")
  final String? emptyTitleKey;

  @override
  Widget build(BuildContext context) {
    // بيخلي رسائل الحالات تتحدث لما اللغة تتغير
    // ignore: unnecessary_statements
    context.locale;

    return BlocBuilder<DocumentsCubit, DocumentsState>(
      builder: (context, state) {
        if (state.status == DocumentsStatus.loading &&
            state.documents.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == DocumentsStatus.failure) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: LocaleKeys.loadFailed.tr(),
            actionLabel: LocaleKeys.retry.tr(),
            onAction: () => context.read<DocumentsCubit>().load(),
          );
        }

        if (state.documents.isEmpty) {
          return EmptyState(
            icon: Icons.search_off,
            title: (emptyTitleKey ?? LocaleKeys.noDocuments).tr(),
            subtitle: LocaleKeys.noDocumentsHint.tr(),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          itemCount: state.documents.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => DocumentTile(
            document: state.documents[index],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DocumentDetailsScreen(
                  document: state.documents[index],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
