import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import 'app_text_field.dart';

/// Read-only field that opens a picker (date, time...) when tapped.
class PickerTile extends StatelessWidget {
  const PickerTile({super.key, required this.label, required this.value, required this.icon, required this.onTap, this.errorText});

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(icon, size: AppSizes.iconMd),
              errorText: errorText,
            ),
            child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ),
      ],
    );
  }
}
