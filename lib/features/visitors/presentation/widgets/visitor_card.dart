import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../domain/visitor.dart';
import '../visitor_ui.dart';

/// Summary card for a visitor, shared by resident and guard screens.
class VisitorCard extends ConsumerWidget {
  const VisitorCard({super.key, required this.visitor, this.onTap, this.actions, this.highlightPending = false});

  final Visitor visitor;
  final VoidCallback? onTap;

  /// Optional action row (approve / reject, mark entry, record exit...).
  final Widget? actions;
  final bool highlightPending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final types = ref.watch(referenceDataOrDefaultsProvider).visitorTypes;
    final typeLabel = lookupLabel(types, visitor.typeCode);
    final (timeIcon, timeLabel) = _timeInfo(visitor);

    return AppCard(
      onTap: onTap,
      accentTone: highlightPending && visitor.status == VisitorStatus.pending ? StatusTone.warning : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: visitor.name, imageUrl: visitor.photoUrl, square: true, tone: visitor.status.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(visitor.name, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        Icon(visitorTypeIcon(visitor.typeCode), size: AppSizes.iconXs, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.xs),
                        Flexible(
                          child: Text(
                            '$typeLabel · ${visitor.flat.label}',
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
              const SizedBox(width: AppSpacing.sm),
              // Shrinks (ellipsis) instead of overflowing with large text.
              Flexible(child: StatusChip(label: visitor.status.label, tone: visitor.status.tone, dense: true)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(timeIcon, size: AppSizes.iconXs, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(timeLabel, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (visitor.purpose.isNotEmpty)
                Flexible(
                  child: Text(
                    visitor.purpose,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
            ],
          ),
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.md),
            actions!,
          ],
        ],
      ),
    );
  }

  static (IconData, String) _timeInfo(Visitor v) {
    switch (v.status) {
      case VisitorStatus.pending:
        return (Icons.schedule_rounded, '${CurrentStrings.value.waitingSince(Formatters.time(v.requestedAt))}${v.gate == null ? '' : ' · ${v.gate!.name}'}');
      case VisitorStatus.preApproved:
        final until = v.validUntil;
        return (Icons.event_available_outlined, until == null ? CurrentStrings.value.inviteActive : CurrentStrings.value.validUntil(Formatters.smartDateTime(until)));
      case VisitorStatus.checkedIn:
        final entry = v.entryAt ?? v.requestedAt;
        return (Icons.login_rounded, CurrentStrings.value.enteredAt(Formatters.smartDateTime(entry)));
      case VisitorStatus.checkedOut:
        return (Icons.logout_rounded, CurrentStrings.value.exitedAt(Formatters.smartDateTime(v.exitAt ?? v.requestedAt)));
      case VisitorStatus.approved:
      case VisitorStatus.rejected:
        return (Icons.history_rounded, '${v.status.label} ${Formatters.smartDateTime(v.decidedAt ?? v.requestedAt)}');
      case VisitorStatus.cancelled:
      case VisitorStatus.expired:
        return (Icons.history_rounded, Formatters.smartDateTime(v.validUntil ?? v.requestedAt));
    }
  }
}
