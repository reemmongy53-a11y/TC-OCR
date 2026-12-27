import 'package:material_ui/material_ui.dart';
import 'package:scan_project/base/app_color.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.prefixIcon,
    this.isPassword = false,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.errorText,
    this.enabled = true,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? prefixIcon;

  /// true: الحقل بيخفي النص وفيه زرار إظهار/إخفاء
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  /// رسالة خطأ بتتحكم فيها الشاشة بنفسها (مثلاً خطأ جاي من السيرفر)
  final String? errorText;
  final bool enabled;

  /// للنصوص الطويلة (مثلاً مراجعة جملة). حقل الباسورد دايماً سطر واحد.
  final int? minLines;
  final int? maxLines;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final fillColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColor.grey.withValues(alpha: 0.45);

    final radius = BorderRadius.circular(12);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
    final noBorder =
    OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          obscureText: widget.isPassword && _obscure,
          keyboardType: widget.isPassword
              ? TextInputType.visiblePassword
              : widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          enableSuggestions: !widget.isPassword,
          autocorrect: !widget.isPassword,
          minLines: widget.isPassword ? null : widget.minLines,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          validator: widget.validator,
          onFieldSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              color: scheme.onSurface.withValues(alpha: 0.45),
            ),
            errorText: widget.errorText,
            prefixIcon: widget.prefixIcon == null
                ? null
                : Icon(widget.prefixIcon, size: 20),
            suffixIcon: widget.isPassword
                ? IconButton(
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            )
                : null,
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: noBorder,
            enabledBorder: noBorder,
            disabledBorder: noBorder,
            focusedBorder: border(scheme.primary, 1.5),
            errorBorder: border(scheme.error, 1),
            focusedErrorBorder: border(scheme.error, 1.5),
          ),
        ),
      ],
    );
  }
}