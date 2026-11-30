import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../app/theme/app_spacing.dart';

/// Six-box numeric code entry (OTP, invite codes) backed by a single text
/// field, so paste and SMS autofill work.
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.controller,
    required this.onCompleted,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    this.onChanged,
    this.autofocus = true,
    this.semanticLabel,
  });

  final TextEditingController controller;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final int length;
  final bool hasError;
  final bool enabled;
  final bool autofocus;
  final String? semanticLabel;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focusNode.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final text = widget.controller.text;

    return Semantics(
      label: context.l10n.codeInputSemantics(widget.semanticLabel ?? context.l10n.verificationCode, widget.length),
      child: SizedBox(
        height: AppSizes.otpBox,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  key: const ValueKey('code-field'),
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  onChanged: (value) {
                    widget.onChanged?.call(value);
                    if (value.length == widget.length) widget.onCompleted(value);
                  },
                ),
              ),
            ),
            IgnorePointer(
              child: Row(
                children: [
                  for (var i = 0; i < widget.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AnimatedContainer(
                        duration: AppDurations.fast,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius: AppRadius.mdAll,
                          border: Border.all(
                            width: _isActive(i, text) || widget.hasError ? AppSizes.borderEmphasis : AppSizes.hairline,
                            color: widget.hasError
                                ? scheme.error
                                : _isActive(i, text)
                                    ? scheme.primary
                                    : scheme.outline,
                          ),
                        ),
                        child: Text(i < text.length ? text[i] : '', style: textTheme.headlineSmall),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isActive(int index, String text) {
    if (!_focusNode.hasFocus) return false;
    final active = text.length >= widget.length ? widget.length - 1 : text.length;
    return index == active;
  }
}
