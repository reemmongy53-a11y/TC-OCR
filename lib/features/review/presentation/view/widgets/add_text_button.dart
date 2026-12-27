import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/review/presentation/cubit/review_cubit.dart';

/// زرار بيضيف سطر الـ OCR ماقراهوش
class AddTextButton extends StatelessWidget {
  const AddTextButton({super.key});

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<ReviewCubit>();
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _AddTextDialog(),
    );
    if (text != null) cubit.addLine(text);
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unnecessary_statements
    context.locale;

    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        onPressed: () => _add(context),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 46),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: const Icon(Icons.add, size: 18),
        label: Text(LocaleKeys.addText.tr()),
      ),
    );
  }
}

class _AddTextDialog extends StatefulWidget {
  const _AddTextDialog();

  @override
  State<_AddTextDialog> createState() => _AddTextDialogState();
}

class _AddTextDialogState extends State<_AddTextDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      scrollable: true,
      title: Text(LocaleKeys.addText.tr()),
      content: SizedBox(
        width: 360,
        child: TextField(
          controller: _controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: LocaleKeys.extractedText.tr(),
            alignLabelWithHint: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  foregroundColor: scheme.onSurface,
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Text(LocaleKeys.cancel.tr()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(_controller.text),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                child: Text(MaterialLocalizations.of(context).okButtonLabel),
              ),
            ),
          ],
        ),
      ],
    );
  }
}