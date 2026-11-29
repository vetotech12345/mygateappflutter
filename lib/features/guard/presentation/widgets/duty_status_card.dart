import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/guard_providers.dart';

/// Shows the guard's duty status with a switch to start / end the shift.
class DutyStatusCard extends ConsumerWidget {
  const DutyStatusCard({super.key, required this.guard});

  final GuardProfile guard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final busy = ref.watch(dutyControllerProvider);
    final onDuty = guard.isOnDuty;
    return AppCard(
      accentTone: onDuty ? null : StatusTone.warning,
      child: Row(
        children: [
          ToneIcon(
            icon: onDuty ? Icons.verified_user_rounded : Icons.do_not_disturb_on_outlined,
            tone: onDuty ? StatusTone.success : StatusTone.warning,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(context.l10n.dutyStatus, style: theme.textTheme.titleSmall),
                    StatusChip(
                      label: onDuty ? context.l10n.onDuty : context.l10n.offDuty,
                      tone: onDuty ? StatusTone.success : StatusTone.warning,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  onDuty ? (guard.shiftLabel ?? context.l10n.dutyRecordingAt(guard.gate.name)) : context.l10n.dutyStartPrompt,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (busy)
            const SizedBox.square(
              dimension: AppSizes.iconMd,
              child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke),
            )
          else
            Semantics(
              label: context.l10n.dutySwitchLabel,
              child: Switch(
                key: const ValueKey('duty-switch'),
                value: onDuty,
                onChanged: (value) async {
                  try {
                    await ref.read(dutyControllerProvider.notifier).setOnDuty(value);
                    if (context.mounted) context.showMessage(value ? context.l10n.shiftStarted : context.l10n.shiftEnded);
                  } catch (error) {
                    if (context.mounted) context.showError(error);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
