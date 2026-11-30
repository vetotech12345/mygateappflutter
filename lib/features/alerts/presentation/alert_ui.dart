import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/emergency_alert.dart';

extension AlertCategoryUi on AlertCategory {
  IconData get icon => switch (this) {
        AlertCategory.medical => Icons.medical_services_outlined,
        AlertCategory.fire => Icons.local_fire_department_outlined,
        AlertCategory.security => Icons.gpp_maybe_outlined,
        AlertCategory.liftStuck => Icons.elevator_outlined,
        AlertCategory.animal => Icons.pets_outlined,
        AlertCategory.other => Icons.warning_amber_rounded,
      };

  /// "Medical emergency", "Lift stuck"... in the app language.
  String get title => switch (this) {
        AlertCategory.medical => CurrentStrings.value.alertTitleMedical,
        AlertCategory.fire => CurrentStrings.value.alertTitleFire,
        AlertCategory.security => CurrentStrings.value.alertTitleSecurity,
        AlertCategory.liftStuck => CurrentStrings.value.alertTitleLiftStuck,
        AlertCategory.animal => CurrentStrings.value.alertTitleAnimal,
        AlertCategory.other => CurrentStrings.value.alertTitleOther,
      };

  /// Short name for the category picker (`label` stays English for the server).
  String get displayLabel => switch (this) {
        AlertCategory.medical => CurrentStrings.value.alertCategoryMedical,
        AlertCategory.other => CurrentStrings.value.alertCategoryOther,
        _ => title,
      };
}

extension AlertStatusUi on AlertStatus {
  /// Resident-facing wording.
  String get label => switch (this) {
        AlertStatus.raised => CurrentStrings.value.alertStatusWaiting,
        AlertStatus.acknowledged => CurrentStrings.value.alertStatusSeen,
        AlertStatus.responding => CurrentStrings.value.alertStatusOnTheWay,
        AlertStatus.resolved => CurrentStrings.value.alertStatusResolved,
        AlertStatus.cancelled => CurrentStrings.value.statusCancelled,
      };

  /// Security-facing wording.
  String get guardLabel => switch (this) {
        AlertStatus.raised => CurrentStrings.value.alertGuardNew,
        AlertStatus.acknowledged => CurrentStrings.value.alertGuardAcknowledged,
        AlertStatus.responding => CurrentStrings.value.alertGuardResponding,
        AlertStatus.resolved => CurrentStrings.value.alertStatusResolved,
        AlertStatus.cancelled => CurrentStrings.value.statusCancelled,
      };

  StatusTone get tone => switch (this) {
        AlertStatus.raised => StatusTone.danger,
        AlertStatus.acknowledged || AlertStatus.responding => StatusTone.warning,
        AlertStatus.resolved => StatusTone.success,
        AlertStatus.cancelled => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        AlertStatus.raised => Icons.notifications_active_outlined,
        AlertStatus.acknowledged => Icons.visibility_outlined,
        AlertStatus.responding => Icons.directions_run_rounded,
        AlertStatus.resolved => Icons.task_alt_rounded,
        AlertStatus.cancelled => Icons.block_rounded,
      };
}

/// One alert in a list.
class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.alert, this.onTap, this.forGuard = false});

  final EmergencyAlert alert;
  final VoidCallback? onTap;
  final bool forGuard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = alert.status;
    return AppCard(
      key: ValueKey('alert-${alert.id}'),
      onTap: onTap,
      accentTone: alert.isOpen ? StatusTone.danger : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneIcon(icon: alert.category.icon, tone: alert.isOpen ? StatusTone.danger : StatusTone.neutral),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${alert.category.title} · ${alert.flat.label}',
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      alert.note ?? CurrentStrings.value.raisedBy(alert.raisedByName),
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Flexible(
                child: StatusChip(
                  label: forGuard ? status.guardLabel : status.label,
                  tone: status.tone,
                  icon: status.icon,
                  dense: true,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  Formatters.relative(alert.raisedAt),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sent → Seen → On the way → Resolved. A cancelled alert shows where it
/// stopped.
class AlertProgress extends StatelessWidget {
  const AlertProgress({super.key, required this.alert});

  final EmergencyAlert alert;

  static List<(AlertStatus, String)> get _steps => [
        (AlertStatus.raised, CurrentStrings.value.alertStepSent),
        (AlertStatus.acknowledged, CurrentStrings.value.alertStatusSeen),
        (AlertStatus.responding, CurrentStrings.value.alertStatusOnTheWay),
        (AlertStatus.resolved, CurrentStrings.value.alertStatusResolved),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reached = switch (alert.status) {
      AlertStatus.raised => 0,
      AlertStatus.acknowledged => 1,
      AlertStatus.responding => 2,
      AlertStatus.resolved => 3,
      AlertStatus.cancelled => alert.acknowledgedAt == null ? 0 : 1,
    };
    final active = (alert.isOpen ? StatusTone.warning : alert.status.tone).resolve(context).solid;
    final inactive = theme.colorScheme.outlineVariant;

    String? detail(AlertStatus step) => switch (step) {
          AlertStatus.raised => Formatters.time(alert.raisedAt),
          AlertStatus.acknowledged when alert.acknowledgedBy != null =>
            '${alert.acknowledgedBy}${alert.acknowledgedAt == null ? '' : ' · ${Formatters.time(alert.acknowledgedAt!)}'}',
          AlertStatus.resolved when alert.closedAt != null && alert.status == AlertStatus.resolved => Formatters.time(alert.closedAt!),
          _ => null,
        };

    return Semantics(
      label: CurrentStrings.value.alertStatusSemantics(alert.status.label),
      excludeSemantics: true,
      child: Column(
        children: [
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: AppSizes.iconLg,
                    height: AppSizes.iconLg,
                    decoration: BoxDecoration(
                      color: i <= reached ? active : theme.colorScheme.surfaceContainerLowest,
                      shape: BoxShape.circle,
                      border: Border.all(color: i <= reached ? active : inactive, width: AppSizes.borderEmphasis),
                    ),
                    child: i <= reached
                        ? Icon(Icons.check_rounded, size: AppSizes.iconSm, color: theme.colorScheme.surfaceContainerLowest)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      _steps[i].$2,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: i <= reached ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (i <= reached && detail(_steps[i].$1) != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    // A long guard name wraps instead of overflowing on small phones.
                    Flexible(
                      child: Text(detail(_steps[i].$1)!, style: theme.textTheme.bodySmall, textAlign: TextAlign.end),
                    ),
                  ],
                ],
              ),
            ),
          if (alert.status == AlertStatus.cancelled) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.block_rounded, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    alert.closedAt == null
                        ? CurrentStrings.value.cancelledByResident
                        : CurrentStrings.value.cancelledByResidentAt(Formatters.time(alert.closedAt!)),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
