import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/kid_exit_pass.dart';

/// What a pass means at a given moment.
enum KidPassPhase { upcoming, validNow, out, overdue, returned, cancelled, expired }

extension KidExitPassUi on KidExitPass {
  KidPassPhase phaseAt(DateTime now) => switch (status) {
        KidPassStatus.active when canExitAt(now) => KidPassPhase.validNow,
        KidPassStatus.active when startsLaterThan(now) => KidPassPhase.upcoming,
        // Window over; the backend marks it expired on its next run.
        KidPassStatus.active => KidPassPhase.expired,
        KidPassStatus.exited => isOverdueAt(now) ? KidPassPhase.overdue : KidPassPhase.out,
        KidPassStatus.returned => KidPassPhase.returned,
        KidPassStatus.cancelled => KidPassPhase.cancelled,
        KidPassStatus.expired => KidPassPhase.expired,
      };

  /// "Today, 4:00 PM – 6:00 PM"
  String get windowLabel {
    final end = Formatters.isSameDay(validFrom, validUntil) ? Formatters.time(validUntil) : Formatters.smartDateTime(validUntil);
    return '${Formatters.smartDateTime(validFrom)} – $end';
  }

  String get firstName => Formatters.firstName(childName);

  String get companionLabel => companion == null ? 'Alone' : 'With $companion';
}

extension KidPassPhaseUi on KidPassPhase {
  String get label => switch (this) {
        KidPassPhase.upcoming => 'Starts later',
        KidPassPhase.validNow => 'Can leave now',
        KidPassPhase.out => 'Out now',
        KidPassPhase.overdue => 'Overdue',
        KidPassPhase.returned => 'Back home',
        KidPassPhase.cancelled => 'Cancelled',
        KidPassPhase.expired => 'Expired',
      };

  StatusTone get tone => switch (this) {
        KidPassPhase.upcoming => StatusTone.info,
        KidPassPhase.validNow => StatusTone.success,
        KidPassPhase.out => StatusTone.warning,
        KidPassPhase.overdue => StatusTone.danger,
        KidPassPhase.returned || KidPassPhase.cancelled || KidPassPhase.expired => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        KidPassPhase.upcoming => Icons.schedule_rounded,
        KidPassPhase.validNow => Icons.check_circle_outline_rounded,
        KidPassPhase.out => Icons.directions_walk_rounded,
        KidPassPhase.overdue => Icons.warning_amber_rounded,
        KidPassPhase.returned => Icons.home_outlined,
        KidPassPhase.cancelled => Icons.block_rounded,
        KidPassPhase.expired => Icons.timer_off_outlined,
      };
}

/// One pass in a list. [showFlat] for security; [action] is shown under the
/// details (gate buttons).
class KidPassCard extends StatelessWidget {
  const KidPassCard({super.key, required this.pass, required this.now, this.onTap, this.showFlat = false, this.action});

  final KidExitPass pass;
  final DateTime now;
  final VoidCallback? onTap;
  final bool showFlat;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = pass.phaseAt(now);
    final details = [
      pass.companionLabel,
      if (pass.note != null) pass.note!,
    ].join(' · ');
    return AppCard(
      key: ValueKey('kid-pass-${pass.id}'),
      onTap: onTap,
      accentTone: phase == KidPassPhase.overdue ? StatusTone.danger : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: pass.childName, size: AppSizes.avatarMd, tone: StatusTone.highlight),
              Gaps.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showFlat ? '${pass.childName} · ${pass.flat.label}' : pass.childName,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(pass.windowLabel, style: theme.textTheme.bodySmall),
                    Text(details, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          Gaps.md,
          Row(
            children: [
              StatusChip(label: phase.label, tone: phase.tone, icon: phase.icon, dense: true),
              Gaps.hSm,
              if (pass.exitAt != null && pass.status == KidPassStatus.exited)
                Expanded(
                  child: Text(
                    'Left ${Formatters.time(pass.exitAt!)} · back by ${Formatters.time(pass.validUntil)}',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          if (action != null) ...[Gaps.md, action!],
        ],
      ),
    );
  }
}
