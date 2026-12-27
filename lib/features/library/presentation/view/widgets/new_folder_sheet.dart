import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/library/presentation/cubit/folders_cubit.dart';

/// دالة الإنشاء: بترجع null لو نجحت، أو مفتاح ترجمة الخطأ
typedef CreateFolderCallback = Future<String?> Function(String name);

/// بيفتح الـ sheet من شاشة المجلدات. لازم FoldersCubit يكون متاح في الـ context.
Future<void> showNewFolderSheet(BuildContext context) {
  final cubit = context.read<FoldersCubit>();

  return showCreateFolderSheet(
    context,
    existingNames: [for (final f in cubit.state.folders) f.name],
    onCreate: cubit.create,
  );
}

/// نفس الـ sheet، لأي شاشة
Future<void> showCreateFolderSheet(
    BuildContext context, {
      required List<String> existingNames,
      required CreateFolderCallback onCreate,
    }) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    // على الشاشات العريضة الـ sheet متتمددش على العرض كله
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _NewFolderSheet(
      existingNames: existingNames,
      onCreate: onCreate,
    ),
  );
}

class _NewFolderSheet extends StatefulWidget {
  const _NewFolderSheet({
    required this.existingNames,
    required this.onCreate,
  });

  final List<String> existingNames;
  final CreateFolderCallback onCreate;

  @override
  State<_NewFolderSheet> createState() => _NewFolderSheetState();
}

class _NewFolderSheetState extends State<_NewFolderSheet> {
  final _controller = TextEditingController();
  bool _saving = false;
  String? _serverErrorKey;

  String get _name => _controller.text.trim();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _saving = true;
      _serverErrorKey = null;
    });

    final errorKey = await widget.onCreate(_name);
    if (!mounted) return;

    if (errorKey == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _saving = false;
        _serverErrorKey = errorKey;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // تحقق فوري من التكرار مع الكتابة، قبل ما نكلم السيرفر
    final isDuplicate = _name.isNotEmpty &&
        widget.existingNames
            .any((n) => n.toLowerCase() == _name.toLowerCase());

    final errorText = isDuplicate
        ? LocaleKeys.errFolderExists.tr()
        : _serverErrorKey?.tr();
    final canCreate = _name.isNotEmpty && !isDuplicate && !_saving;

    // بيرفع الـ sheet فوق الكيبورد
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + keyboardInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.newFolder.tr(),
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: LocaleKeys.folderNameLabel.tr(),
            hint: LocaleKeys.folderNameHint.tr(),
            controller: _controller,
            prefixIcon: Icons.folder_outlined,
            textInputAction: TextInputAction.done,
            errorText: errorText,
            onChanged: (_) => setState(() => _serverErrorKey = null),
            onSubmitted: canCreate ? (_) => _create() : null,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: canCreate ? _create : null,
            style: FilledButton.styleFrom(
              disabledBackgroundColor: scheme.primary.withValues(alpha: 0.35),
              disabledForegroundColor: Colors.white,
            ),
            child: _saving
                ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(LocaleKeys.createFolder.tr()),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: Text(LocaleKeys.cancel.tr()),
          ),
        ],
      ),
    );
  }
}