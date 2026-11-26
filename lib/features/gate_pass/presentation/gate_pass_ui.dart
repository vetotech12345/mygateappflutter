import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/gate_pass.dart';

/// What a pass means at a given moment.
enum GatePassPhase { upcoming, validNow, exited, rejected, cancelled, expired }

extension GatePassUi on GatePass {
  GatePassPhase phaseAt(DateTime now) => switch (status) {
        GatePassStatus.active when canExitAt(now) => GatePassPhase.validNow,
        GatePassStatus.active when startsLaterThan(now) => GatePassPhase.upcoming,
        // Window over; the backend marks it expired on its next run.
        GatePassStatus.active => GatePassPhase.expired,
        GatePassStatus.exited => GatePassPhase.exited,
        GatePassStatus.rejected => GatePassPhase.rejected,
        GatePassStatus.cancelled => GatePassPhase.cancelled,
        GatePassStatus.expired => GatePassPhase.expired,
      };

  /// "Today, 10:00 AM – 9:00 PM"
  String get windowLabel {
    final end = Formatters.isSameDay(validFrom, validUntil) ? Formatters.time(validUntil) : Formatters.smartDateTime(validUntil);
    return '${Formatters.smartDateTime(validFrom)} – $end';
  }

  /// "6 × Carton box, Study table, 2 × Plastic chair"
  String get itemsSummary => items.map((i) => i.label).join(', ');

  /// Message the resident sends to the person carrying the items.
  String shareText({String? societyName}) {
    final where = [?societyName, flat.label].join(', ');
    return 'Gate pass for $where: $itemsSummary. Show code $code at the gate. Valid $windowLabel.';
  }
}

extension GatePassPurposeUi on GatePassPurpose {
  IconData get icon => switch (this) {
        GatePassPurpose.shifting => Icons.local_shipping_outlined,
        GatePassPurpose.repair => Icons.build_outlined,
        GatePassPurpose.sale => Icons.sell_outlined,
        GatePassPurpose.donation => Icons.volunteer_activism_outlined,
        GatePassPurpose.other => Icons.inventory_2_outlined,
      };
}

extension GatePassPhaseUi on GatePassPhase {
  String get label => switch (this) {
        GatePassPhase.upcoming => 'Starts later',
        GatePassPhase.validNow => 'Valid now',
        GatePassPhase.exited => 'Items let out',
        GatePassPhase.rejected => 'Stopped at gate',
        GatePassPhase.cancelled => 'Cancelled',
        GatePassPhase.expired => 'Expired',
      };

  StatusTone get tone => switch (this) {
        GatePassPhase.upcoming => StatusTone.info,
        GatePassPhase.validNow => StatusTone.success,
        GatePassPhase.exited => StatusTone.neutral,
        GatePassPhase.rejected => StatusTone.danger,
        GatePassPhase.cancelled || GatePassPhase.expired => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        GatePassPhase.upcoming => Icons.schedule_rounded,
        GatePassPhase.validNow => Icons.check_circle_outline_rounded,
        GatePassPhase.exited => Icons.logout_rounded,
        GatePassPhase.rejected => Icons.block_rounded,
        GatePassPhase.cancelled => Icons.cancel_outlined,
        GatePassPhase.expired => Icons.timer_off_outlined,
      };
}

/// One pass in a list. [showFlat] for security.
class GatePassCard extends StatelessWidget {
  const GatePassCard({super.key, required this.pass, required this.now, this.onTap, this.showFlat = false});

  final GatePass pass;
  final DateTime now;
  final VoidCallback? onTap;
  final bool showFlat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = pass.phaseAt(now);
    return AppCard(
      key: ValueKey('gate-pass-${pass.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: pass.purpose.icon, tone: phase == GatePassPhase.validNow ? StatusTone.success : StatusTone.info),
              Gaps.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      showFlat ? '${pass.purpose.label} · ${pass.flat.label}' : pass.purpose.label,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(pass.itemsSummary, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('${pass.carrierName} · ${pass.windowLabel}', style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          Gaps.md,
          Row(
            children: [
              StatusChip(label: phase.label, tone: phase.tone, icon: phase.icon, dense: true),
              const Spacer(),
              if (!showFlat && pass.isCurrent)
                Text('Code ${pass.code}', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The code the carrier shows at the gate, with a copy-message button.
class GatePassCodeCard extends StatelessWidget {
  const GatePassCodeCard({super.key, required this.pass, this.societyName});

  final GatePass pass;
  final String? societyName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(gradient: semantic.heroGradient, borderRadius: AppRadius.lgAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gate pass code', style: theme.textTheme.labelLarge?.copyWith(color: semantic.onHeroMuted)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Gate pass code ${pass.code.split('').join(' ')}',
                  excludeSemantics: true,
                  child: Text(
                    pass.code.split('').join(' '),
                    key: const ValueKey('gate-pass-code'),
                    style: theme.textTheme.displaySmall?.copyWith(color: semantic.onHero),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copy message for ${pass.carrierName}',
                icon: Icon(Icons.copy_rounded, color: semantic.onHero),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: pass.shareText(societyName: societyName)));
                  if (context.mounted) context.showMessage('Message copied. Send it to ${pass.carrierName} in any chat app.');
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Share it with ${pass.carrierName}. Security checks the code and the items before letting them out.',
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.onHeroMuted),
          ),
        ],
      ),
    );
  }
}
