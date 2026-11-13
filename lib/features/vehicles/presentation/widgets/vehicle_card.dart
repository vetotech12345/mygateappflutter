import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../parking/presentation/shared/parking_ui.dart';
import '../../../parking/presentation/shared/parking_widgets.dart';
import '../../domain/vehicle.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle, this.onTap});

  final Vehicle vehicle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = vehicle;
    final details = [
      if (v.description.isNotEmpty) v.description else v.vehicleType.label,
      v.flat.label,
      if (v.assignedSlot != null) 'Slot ${v.assignedSlot!.number}',
    ].join(' · ');
    return AppCard(
      key: ValueKey('vehicle-${v.id}'),
      onTap: onTap,
      child: Row(
        children: [
          ToneIcon(icon: v.vehicleType.icon, tone: v.isActive ? v.status.tone : StatusTone.neutral),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VehiclePlate(number: v.registrationNumber),
                const SizedBox(height: AppSpacing.xs),
                Text(details, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xs),
                // Under the details (not beside them) so large text never
                // squeezes the plate.
                if (!v.isActive)
                  const StatusChip(label: 'Inactive', tone: StatusTone.neutral, dense: true)
                else
                  StatusChip(label: v.status.label, tone: v.status.tone, icon: v.status.icon, dense: true),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Upper-cases typed registration numbers.
class UpperCaseTextFormatter extends TextInputFormatter {
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
