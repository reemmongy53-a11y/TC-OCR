import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';

class DeleteDocumentButton extends StatelessWidget {
  const DeleteDocumentButton({
    super.key,
    required this.documentId,
    this.popAfterDelete = true,
    this.labeled = false,
  });

  /// اسم route شاشة الفولدر، عشان نرجع لها بعد المسح
  static const folderRoute = 'folder';

  final String documentId;

  /// false في القوائم
  final bool popAfterDelete;

  /// زرار بكلام بدل قايمة ⋮
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<LibraryRepository>();
    return _DeleteAction(
      title: LocaleKeys.deleteDocument,
      message: LocaleKeys.deleteDocumentMessage,
      labeled: labeled,
      onDelete: () => repository.deleteDocument(documentId),
      // بنعدّي شاشة "تم الحفظ" ونقف عند الفولدر أو الرئيسية
      close: popAfterDelete
          ? (navigator) => navigator.popUntil(
            (route) => route.isFirst || route.settings.name == folderRoute,
      )
          : null,
    );
  }
}

class DeleteFolderButton extends StatelessWidget {
  const DeleteFolderButton({super.key, required this.folderId});

  final String folderId;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<LibraryRepository>();
    return _DeleteAction(
      title: LocaleKeys.deleteFolder,
      message: LocaleKeys.deleteFolderMessage,
      onDelete: () => repository.deleteFolder(folderId),
      close: (navigator) => navigator.pop(),
    );
  }
}

class _DeleteAction extends StatelessWidget {
  const _DeleteAction({
    required this.title,
    required this.message,
    required this.onDelete,
    this.close,
    this.labeled = false,
  });

  /// مفاتيح ترجمة
  final String title;
  final String message;
  final Future<void> Function() onDelete;

  /// التنقل بعد المسح
  final void Function(NavigatorState navigator)? close;
  final bool labeled;

  Future<void> _delete(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(title.tr()),
          content: Text(message.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(LocaleKeys.cancel.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: Text(title.tr()),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;

    try {
      await onDelete();
      if (navigator.mounted) close?.call(navigator);
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(LocaleKeys.deletedSuccessfully.tr()),
        ),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.messageKey.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (labeled) {
      return TextButton.icon(
        onPressed: () => _delete(context),
        style: TextButton.styleFrom(
          foregroundColor: scheme.error,
          minimumSize: const Size(0, 36),
        ),
        icon: const Icon(Icons.delete_outline, size: 18),
        label: Text(title.tr()),
      );
    }

    return PopupMenuButton<void>(
      icon: Icon(Icons.more_vert, size: 20, color: scheme.onSurfaceVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          onTap: () => _delete(context),
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 20, color: scheme.error),
              const SizedBox(width: 10),
              Text(title.tr(), style: TextStyle(color: scheme.error)),
            ],
          ),
        ),
      ],
    );
  }
}