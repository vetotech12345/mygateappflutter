import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/domestic_help_providers.dart';
import '../../domain/domestic_staff.dart';

IconData staffCategoryIcon(String code) => switch (code) {
      'MAID' => Icons.cleaning_services_outlined,
      'DRIVER' => Icons.directions_car_outlined,
      'COOK' => Icons.restaurant_outlined,
      'CLEANER' => Icons.local_laundry_service_outlined,
      _ => Icons.person_outline_rounded,
    };

class PresenceChip extends StatelessWidget {
  const PresenceChip({super.key, required this.isInside, this.dense = true});

  final bool isInside;
  final bool dense;

  @override
  Widget build(BuildContext context) => StatusChip(
        label: isInside ? CurrentStrings.value.staffInside : CurrentStrings.value.staffOutside,
        tone: isInside ? StatusTone.success : StatusTone.neutral,
        dense: dense,
      );
}

String staffLastSeen(DomesticStaff staff) {
  if (staff.isInside && staff.lastCheckInAt != null) return CurrentStrings.value.checkedInAt(Formatters.smartDateTime(staff.lastCheckInAt!));
  if (staff.lastCheckOutAt != null) return CurrentStrings.value.leftAt(Formatters.smartDateTime(staff.lastCheckOutAt!));
  return CurrentStrings.value.noRecentEntries;
}

class StaffCard extends ConsumerWidget {
  const StaffCard({super.key, required this.staff, this.onTap, this.actions});

  final DomesticStaff staff;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).staffCategories, staff.categoryCode);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: staff.name, imageUrl: staff.photoUrl, tone: staff.isInside ? StatusTone.success : StatusTone.neutral),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(staff.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        Icon(staffCategoryIcon(staff.categoryCode), size: AppSizes.iconXs, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            '$category · ${staff.assignedFlats.map((f) => f.label).join(', ')}',
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PresenceChip(isInside: staff.isInside),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(staffLastSeen(staff), style: theme.textTheme.bodySmall),
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.md),
            actions!,
          ],
        ],
      ),
    );
  }
}

/// Guard check-in / check-out. Disabled with an explanation when the guard
/// lacks the staff-attendance permission (the backend enforces it as well).
class StaffAttendanceButton extends ConsumerWidget {
  const StaffAttendanceButton({super.key, required this.staff, this.large = false});

  final DomesticStaff staff;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(currentUserProvider)?.guard;
    final allowed = guard?.can(GuardPermission.staffAttendance) ?? false;
    final busy = ref.watch(staffBusyProvider).contains(staff.id);
    final checkingOut = staff.isInside;

    if (!allowed) {
      return Text(
        CurrentStrings.value.noStaffPermission,
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return AppButton(
      key: ValueKey('attendance-${staff.id}'),
      variant: checkingOut ? AppButtonVariant.tonal : AppButtonVariant.primary,
      label: checkingOut ? CurrentStrings.value.checkOut : CurrentStrings.value.checkIn,
      icon: checkingOut ? Icons.logout_rounded : Icons.login_rounded,
      size: large ? AppButtonSize.large : AppButtonSize.regular,
      isLoading: busy,
      onPressed: () async {
        try {
          final actions = ref.read(staffActionsProvider);
          await (checkingOut ? actions.checkOut(staff.id) : actions.checkIn(staff.id));
          if (context.mounted) context.showMessage(checkingOut ? CurrentStrings.value.staffCheckedOut(staff.name) : CurrentStrings.value.staffCheckedIn(staff.name));
        } catch (error) {
          if (context.mounted) context.showError(error);
        }
      },
    );
  }
}

class AttendanceTile extends StatelessWidget {
  const AttendanceTile({super.key, required this.record, this.showName = false});

  final AttendanceRecord record;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final out = record.checkOutAt;
    final times = '${Formatters.time(record.checkInAt)} – ${out == null ? CurrentStrings.value.nowLabel : Formatters.time(out)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          ToneIcon(
            icon: out == null ? Icons.login_rounded : Icons.event_available_outlined,
            tone: out == null ? StatusTone.success : StatusTone.neutral,
            size: AppSizes.avatarSm,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showName ? record.staffName : Formatters.weekdayDate(record.checkInAt),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  showName ? '${Formatters.weekdayDate(record.checkInAt)} · $times' : times,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            out == null ? CurrentStrings.value.staffInside : Formatters.duration(record.duration),
            style: theme.textTheme.labelMedium?.copyWith(color: out == null ? context.successColor : theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

extension on BuildContext {
  Color get successColor => StatusTone.success.resolve(this).solid;
}
