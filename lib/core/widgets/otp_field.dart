import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// حقل كود (OTP). جواه TextField واحد مخفي بيستقبل الكتابة واللصق والـ autofill،
/// والمربعات للعرض بس. كده بيشتغل كويس على موبايل وويب وديسكتوب.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.controller,
    this.length = 6,
    this.onCompleted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool enabled;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // الكود دايماً بيتكتب من الشمال لليمين حتى في العربي
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          final boxWidth =
          ((constraints.maxWidth - gap * (widget.length - 1)) /
              widget.length)
              .clamp(36.0, 52.0);
          final boxHeight = boxWidth * 1.15;

          return SizedBox(
            height: boxHeight,
            child: Stack(
              children: [
                ListenableBuilder(
                  listenable:
                  Listenable.merge([widget.controller, _focusNode]),
                  builder: (context, _) {
                    final text = widget.controller.text;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) const SizedBox(width: gap),
                          _OtpBox(
                            width: boxWidth,
                            height: boxHeight,
                            char: i < text.length ? text[i] : '',
                            isActive: _focusNode.hasFocus && i == text.length,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                // الحقل الحقيقي: شفاف وفوق المربعات
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled,
                      autofocus: true,
                      showCursor: false,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      maxLength: widget.length,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                      ),
                      onChanged: (value) {
                        if (value.length == widget.length) {
                          widget.onCompleted?.call(value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.width,
    required this.height,
    required this.char,
    required this.isActive,
  });

  final double width;
  final double height;
  final String char;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final borderColor = isActive
        ? scheme.primary
        : (char.isNotEmpty ? scheme.outline : scheme.outlineVariant);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: isActive ? 2 : 1),
      ),
      child: Text(
        char,
        style: theme.textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
