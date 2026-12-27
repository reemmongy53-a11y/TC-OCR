
// lib/features/library/presentation/view/widgets/export_sheet.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/core/widgets/app_text_field.dart';
import 'package:scan_project/features/library/domain/entities/document_entity.dart';
import 'package:scan_project/features/library/domain/entities/export_file.dart';
import 'package:scan_project/features/library/domain/repositories/library_repository.dart';
import 'package:scan_project/features/library/presentation/cubit/export_cubit.dart';

Future<void> showExportSheet(
    BuildContext context,
    DocumentEntity document,
    ) async {
  final repository = context.read<LibraryRepository>();
  final messenger = ScaffoldMessenger.of(context);

  final done = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => BlocProvider(
      create: (_) => ExportCubit(repository, document.id),
      child: _ExportSheet(initialName: document.title),
    ),
  );

  if (done == true) {
    messenger.showSnackBar(
      SnackBar(content: Text(LocaleKeys.exportDone.tr())),
    );
  }
}

class _ExportSheet extends StatefulWidget {
  const _ExportSheet({required this.initialName});

  final String initialName;

  @override
  State<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<_ExportSheet> {
  late final _name = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _label(ExportFormat format) => switch (format) {
    ExportFormat.pdf => 'PDF',
    ExportFormat.docx => 'Word',
    ExportFormat.xlsx => 'Excel',
    ExportFormat.txt => LocaleKeys.exportText.tr(),
    ExportFormat.original => LocaleKeys.exportOriginal.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<ExportCubit, ExportState>(
      listenWhen: (p, c) => c.status == ExportStatus.done,
      listener: (context, state) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final cubit = context.read<ExportCubit>();
        final loading = state.status == ExportStatus.loading;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                LocaleKeys.exportDocument.tr(),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(LocaleKeys.exportFormat.tr()),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final format in ExportFormat.values)
                    ChoiceChip(
                      label: Text(_label(format)),
                      selected: state.format == format,
                      onSelected:
                      loading ? null : (_) => cubit.select(format),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: LocaleKeys.fileName.tr(),
                controller: _name,
                textInputAction: TextInputAction.done,
              ),
              if (state.status == ExportStatus.failure) ...[
                const SizedBox(height: 8),
                Text(
                  (state.errorKey ?? LocaleKeys.errUnknown).tr(),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: loading ? null : () => cubit.export(_name.text),
                child: loading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Text(LocaleKeys.saveToDevice.tr()),
              ),
            ],
          ),
        );
      },
    );
  }
}

