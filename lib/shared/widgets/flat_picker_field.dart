import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_spacing.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/choice_chip_bar.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/select_field.dart';
import '../models/society_refs.dart';
import '../services/reference_data/reference_data_providers.dart';

/// Tower chips plus a searchable flat picker, loaded from the backend.
class FlatPickerField extends ConsumerStatefulWidget {
  const FlatPickerField({super.key, required this.value, required this.onChanged});

  final FlatRef? value;
  final ValueChanged<FlatRef?> onChanged;

  @override
  ConsumerState<FlatPickerField> createState() => _FlatPickerFieldState();
}

class _FlatPickerFieldState extends ConsumerState<FlatPickerField> {
  String? _tower;

  @override
  Widget build(BuildContext context) {
    final flatsValue = ref.watch(societyFlatsProvider);
    return flatsValue.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: LinearProgressIndicator(),
      ),
      error: (error, _) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(societyFlatsProvider)),
      data: (flats) {
        final towers = flats.map((f) => f.tower).toSet().toList()..sort();
        final tower = _tower ?? widget.value?.tower ?? (towers.isEmpty ? null : towers.first);
        final options = flats.where((f) => f.tower == tower).toList()
          ..sort((a, b) => (int.tryParse(a.number) ?? 0).compareTo(int.tryParse(b.number) ?? 0));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const FieldLabel('Destination tower'),
            ChoiceChipBar<String>(
              large: true,
              wrap: true,
              options: [for (final t in towers) ChipOption(value: t, label: 'Tower $t')],
              selected: tower,
              onSelected: (value) {
                setState(() => _tower = value);
                if (widget.value?.tower != value) widget.onChanged(null);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            SelectField<FlatRef>(
              key: ValueKey('flat-select-$tower-${widget.value?.id}'),
              label: 'Destination flat',
              hint: 'Select flat',
              sheetTitle: 'Tower $tower',
              prefixIcon: Icons.door_front_door_outlined,
              options: options,
              value: widget.value,
              labelOf: (flat) => 'Flat ${flat.number}  ·  ${flat.label}',
              onChanged: widget.onChanged,
              validator: (value) => value == null ? 'Select the destination flat' : null,
            ),
          ],
        );
      },
    );
  }
}
