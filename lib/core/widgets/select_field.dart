import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../app/theme/app_spacing.dart';
import 'app_search_field.dart';
import 'app_text_field.dart';
import 'empty_state.dart';

/// Form field that opens a searchable bottom-sheet picker. Suitable for long
/// lists such as flats.
class SelectField<T> extends FormField<T> {
  SelectField({
    super.key,
    required String label,
    required List<T> options,
    required String Function(T option) labelOf,
    required ValueChanged<T> onChanged,
    T? value,
    String? hint,
    String? sheetTitle,
    IconData? prefixIcon,
    super.enabled = true,
    super.validator,
  }) : super(
          initialValue: value,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          builder: (field) {
            final context = field.context;
            final theme = Theme.of(context);
            final enabled = field.widget.enabled;
            Future<void> open() async {
              final picked = await showModalBottomSheet<T>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _SelectionSheet<T>(
                  title: sheetTitle ?? label,
                  options: options,
                  labelOf: labelOf,
                  selected: field.value,
                ),
              );
              if (picked != null) {
                field.didChange(picked);
                onChanged(picked);
              }
            }

            final current = field.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                FieldLabel(label),
                InkWell(
                  onTap: enabled ? open : null,
                  borderRadius: AppRadius.mdAll,
                  child: InputDecorator(
                    isEmpty: current == null,
                    decoration: InputDecoration(
                      hintText: hint ?? context.l10n.selectHint,
                      errorText: field.errorText,
                      enabled: enabled,
                      prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: AppSizes.iconMd),
                      suffixIcon: const Icon(Icons.expand_more_rounded),
                    ),
                    child: current == null
                        ? null
                        : Text(labelOf(current), style: theme.textTheme.bodyLarge),
                  ),
                ),
              ],
            );
          },
        );
}

class _SelectionSheet<T> extends StatefulWidget {
  const _SelectionSheet({required this.title, required this.options, required this.labelOf, this.selected});

  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = widget.options
        .where((o) => widget.labelOf(o).toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (context, controller) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: AppSpacing.screenHorizontal,
              child: Text(widget.title, style: theme.textTheme.titleLarge),
            ),
            if (widget.options.length > 8)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: AppSearchField(
                  hint: context.l10n.search,
                  debounce: Duration.zero,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyState(icon: Icons.search_off_rounded, title: context.l10n.noMatches, compact: true)
                  : ListView.builder(
                      controller: controller,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final option = filtered[index];
                        final isSelected = option == widget.selected;
                        return ListTile(
                          title: Text(widget.labelOf(option)),
                          trailing: isSelected
                              ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                              : null,
                          selected: isSelected,
                          onTap: () => Navigator.of(context).pop(option),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
