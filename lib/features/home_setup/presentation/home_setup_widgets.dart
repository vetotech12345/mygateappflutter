import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/home_setup.dart';

/// A labelled box that shows the current choice with a ▼, like a dropdown;
/// tapping it opens the matching picker.
class ChoiceBox extends StatelessWidget {
  const ChoiceBox({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.hint,
    this.searchStyle = false,
  });

  final String label;
  final String? value;
  final String? hint;
  final VoidCallback? onTap;

  /// Shows a search icon instead of ▼ (Society before one is picked).
  final bool searchStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          FieldLabel(label),
          Semantics(
            button: true,
            label: '$label: ${value ?? hint ?? ''}',
            excludeSemantics: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: AppRadius.mdAll,
              child: InputDecorator(
                isEmpty: value == null,
                decoration: InputDecoration(
                  hintText: hint,
                  enabled: onTap != null,
                  suffixIcon: Icon(searchStyle ? Icons.search_rounded : Icons.arrow_drop_down_rounded),
                ),
                child: value == null ? null : Text(value!, style: theme.textTheme.bodyLarge),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small caps section title, e.g. "SELECT BUILDING".
class CapsHeader extends StatelessWidget {
  const CapsHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.md, 0, AppSpacing.sm),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Status of one of the user's flats.
class HomeStatusChip extends StatelessWidget {
  const HomeStatusChip(this.status, {super.key});

  final HomeRequestStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
        HomeRequestStatus.pending => const StatusChip(label: 'Pending Approval', tone: StatusTone.danger, dense: true),
        HomeRequestStatus.active => const StatusChip(label: 'Approved', tone: StatusTone.success, dense: true),
        HomeRequestStatus.rejected => const StatusChip(label: 'Not approved', tone: StatusTone.neutral, dense: true),
      };
}

/// One flat in My homes: where it is, what the user said, and its status.
class HomeRequestCard extends StatelessWidget {
  const HomeRequestCard({super.key, required this.home, this.onCancel, this.busy = false});

  final HomeRequest home;
  final VoidCallback? onCancel;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final details = [
      if (home.relation != null) home.relation!.label else if (home.isOwner) 'Owner' else 'Resident',
      if (home.occupancyStatus != null) home.occupancyStatus!.label,
    ].join(' · ');
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(Icons.home_outlined, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(home.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        [home.building, home.society.city].whereType<String>().join(', '),
                        style: muted,
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(details, style: muted),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                HomeStatusChip(home.status),
              ],
            ),
            if (home.isPending) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Sent ${Formatters.relative(home.createdAt)}. The society office will check it and you will get a '
                'notification once it is approved.',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (home.status == HomeRequestStatus.rejected) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                home.rejectionReason == null
                    ? 'The society office did not approve this request. Contact them for details.'
                    : 'Reason: ${home.rejectionReason}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (home.documents.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.attach_file_rounded, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      home.documents.map((d) => d.name).join(', '),
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (onCancel != null && home.cancellable) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: ValueKey('cancel-home-${home.id}'),
                  onPressed: busy ? null : onCancel,
                  icon: busy
                      ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.close_rounded),
                  label: const Text('Withdraw request'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
