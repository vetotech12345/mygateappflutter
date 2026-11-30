import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/l10n.dart';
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
  /// The purpose in the app language (`label` stays English for the server log).
  String get displayLabel => switch (this) {
        GatePassPurpose.shifting => CurrentStrings.value.gpPurposeShifting,
        GatePassPurpose.repair => CurrentStrings.value.gpPurposeRepair,
        GatePassPurpose.sale => CurrentStrings.value.gpPurposeSale,
        GatePassPurpose.donation => CurrentStrings.value.gpPurposeDonation,
        GatePassPurpose.other => CurrentStrings.value.gpPurposeOther,
      };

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
        GatePassPhase.upcoming => CurrentStrings.value.startsLater,
        GatePassPhase.validNow => CurrentStrings.value.sectionValidNow,
        GatePassPhase.exited => CurrentStrings.value.gpPhaseExited,
        GatePassPhase.rejected => CurrentStrings.value.gpPhaseRejected,
        GatePassPhase.cancelled => CurrentStrings.value.statusCancelled,
        GatePassPhase.expired => CurrentStrings.value.statusExpired,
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
                      showFlat ? '${pass.purpose.displayLabel} · ${pass.flat.label}' : pass.purpose.displayLabel,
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
                Text(context.l10n.codeValue(pass.code), style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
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
          Text(context.l10n.gatePassCodeLabel, style: theme.textTheme.labelLarge?.copyWith(color: semantic.onHeroMuted)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: context.l10n.gatePassCodeSemantics(pass.code.split('').join(' ')),
                  excludeSemantics: true,
                  child: Text(
                    pass.code.split('').join(' '),
                    key: const ValueKey('gate-pass-code'),
                    style: theme.textTheme.displaySmall?.copyWith(color: semantic.onHero),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.copyMessageFor(pass.carrierName),
                icon: Icon(Icons.copy_rounded, color: semantic.onHero),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: pass.shareText(societyName: societyName)));
                  if (context.mounted) context.showMessage(context.l10n.messageCopiedSendTo(pass.carrierName));
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.gpShareWith(pass.carrierName),
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.onHeroMuted),
          ),
        ],
      ),
    );
  }
}
