import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import 'app_button.dart';
import 'app_text_field.dart';

/// Asks the user to confirm an action. Returns `true` when confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton.outlined(label: cancelLabel ?? context.l10n.cancel, onPressed: () => Navigator.of(context).pop(false)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: destructive
                  ? AppButton.destructive(label: confirmLabel, onPressed: () => Navigator.of(context).pop(true))
                  : AppButton(label: confirmLabel, onPressed: () => Navigator.of(context).pop(true)),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Bottom sheet asking for an optional reason (e.g. rejecting a visitor).
/// Returns `null` when dismissed, otherwise the (possibly empty) reason.
Future<String?> showReasonSheet(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String hint = 'Add a reason (optional)',
  List<String> suggestions = const [],
  int maxLength = 200,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _ReasonSheet(
      title: title,
      confirmLabel: confirmLabel,
      hint: hint,
      suggestions: suggestions,
      maxLength: maxLength,
    ),
  );
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({
    required this.title,
    required this.confirmLabel,
    required this.hint,
    required this.suggestions,
    required this.maxLength,
  });

  final String title;
  final String confirmLabel;
  final String hint;
  final List<String> suggestions;
  final int maxLength;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          if (widget.suggestions.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final suggestion in widget.suggestions)
                  ActionChip(
                    label: Text(suggestion),
                    onPressed: () => setState(() => _controller.text = suggestion),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          AppTextField(
            controller: _controller,
            hint: widget.hint,
            maxLines: 3,
            maxLength: widget.maxLength,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton.destructive(
            label: widget.confirmLabel,
            onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          ),
        ],
      ),
    );
  }
}
