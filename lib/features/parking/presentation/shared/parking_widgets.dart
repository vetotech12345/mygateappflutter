import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import 'parking_ui.dart';

/// A registration number drawn like a number plate.
class VehiclePlate extends StatelessWidget {
  const VehiclePlate({super.key, required this.number, this.large = false});

  final String number;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = VehicleNumber.display(number);
    final style = (large ? theme.textTheme.headlineSmall : theme.textTheme.titleSmall)?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: large ? 2 : 1.1,
      color: scheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: CurrentStrings.value.vehicleNumberSemantics(text),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: large ? AppSpacing.lg : AppSpacing.sm,
          vertical: large ? AppSpacing.sm : AppSpacing.xxs + 1,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: AppRadius.smAll,
          border: Border.all(color: scheme.onSurface.withValues(alpha: 0.75), width: large ? 2 : 1.2),
        ),
        child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// Marks screens that run on simulated parking data. Shown only in mock
/// builds, so simulated results are never mistaken for real ones.
class ParkingDemoBanner extends ConsumerWidget {
  const ParkingDemoBanner({super.key, this.bottomSpacing = AppSpacing.lg});

  final double bottomSpacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(parkingBackendModeProvider) != ParkingBackendMode.mock) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: const InlineBanner(
        title: 'Simulated parking data',
        message: "The server doesn't offer parking yet, so this screen uses demo data. "
            'Nothing is sent to a real server and nobody is charged.',
        tone: StatusTone.highlight,
        icon: Icons.science_outlined,
      ),
    );
  }
}

class PermissionDeniedView extends StatelessWidget {
  const PermissionDeniedView({
    super.key,
    this.title,
    this.message,
  });

  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) =>
      EmptyState(
        icon: Icons.lock_outline_rounded,
        title: title ?? context.l10n.permissionRequired,
        message: message ?? context.l10n.vehiclePermissionMessage,
        tone: StatusTone.danger,
      );
}

/// A charge calculated by the backend, shown line by line.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.quote, this.title, this.footnote});

  final ParkingQuote quote;
  final String? title;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, Money amount, {bool emphasis = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs + 1),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: emphasis ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium),
              ),
              Text(
                amount.format(),
                style: (emphasis ? theme.textTheme.titleLarge : theme.textTheme.bodyMedium)
                    ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        );

    final expires = quote.expiresAt;
    return AppCard(
      key: const ValueKey('quote-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ToneIcon(icon: Icons.calculate_rounded, tone: StatusTone.highlight, size: AppSizes.avatarSm),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(title ?? context.l10n.feeEstimate, style: theme.textTheme.titleMedium)),
              StatusChip(label: context.l10n.fromServer, tone: StatusTone.info, icon: Icons.cloud_done_outlined, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (quote.rate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                '${quote.rate!.name} · ${quote.rate!.amount.format()} ${quote.rate!.billingUnit.label}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          for (final line in quote.lines) row(line.label, line.amount),
          const Divider(height: AppSpacing.lg),
          row(context.l10n.subtotal, quote.subtotal),
          if (!quote.tax.isZero) row(quote.taxLabel ?? context.l10n.tax, quote.tax),
          const SizedBox(height: AppSpacing.xs),
          row(context.l10n.total, quote.total, emphasis: true),
          const SizedBox(height: AppSpacing.sm),
          Text(
            footnote ??
                (expires == null
                    ? context.l10n.quoteFootnote(Formatters.time(quote.calculatedAt))
                    : context.l10n.quoteFootnoteWithExpiry(Formatters.time(quote.calculatedAt), Formatters.time(expires))),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Result of an availability check.
class AvailabilityCard extends StatelessWidget {
  const AvailabilityCard({super.key, required this.availability});

  final ParkingAvailability availability;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = availability;
    final kind = a.usage == ParkingUsage.paid ? context.l10n.pkKindPaid : a.usage.label.toLowerCase();
    if (!a.hasCapacity) {
      return InlineBanner(
        key: const ValueKey('availability-none'),
        title: context.l10n.availabilityNone(kind),
        message: [
          if (a.nextAvailableAt != null) context.l10n.slotFreesAround(Formatters.smartDateTime(a.nextAvailableAt!)),
          if (a.paidAlternativeAvailable) context.l10n.paidAlternative,
          if (a.nextAvailableAt == null && !a.paidAlternativeAvailable) context.l10n.tryDifferentTime,
        ].join(' '),
        tone: StatusTone.danger,
        icon: Icons.local_parking_rounded,
      );
    }
    return AppCard(
      key: const ValueKey('availability-free'),
      accentTone: StatusTone.success,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ToneIcon(icon: Icons.check_circle_rounded, tone: StatusTone.success, size: AppSizes.avatarSm),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  context.l10n.slotsFreeOf(
                    a.availableSlots,
                    a.totalSlots,
                    kind,
                    a.vehicleType.isTwoWheeler ? context.l10n.twoWheeler : a.vehicleType.label.toLowerCase(),
                  ),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${Formatters.smartDateTime(a.from)} – ${Formatters.time(a.until)}. A slot is assigned when the booking is confirmed.',
            style: theme.textTheme.bodySmall,
          ),
          for (final area in a.areas) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(child: Text(area.area.name, style: theme.textTheme.bodyMedium)),
                Text('${area.available}/${area.total} free', style: theme.textTheme.labelMedium),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One entry/exit record.
class ParkingSessionCard extends StatelessWidget {
  const ParkingSessionCard({super.key, required this.session, this.onTap, this.trailing});

  final ParkingSession session;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = session;
    final now = DateTime.now();
    final subtitle = [
      s.category.label,
      if (s.visitorName != null) s.visitorName!,
      if (s.flat != null) s.flat!.label,
      if (s.slot != null) CurrentStrings.value.slotNumber(s.slot!.number),
    ].join(' · ');
    final due = s.charges.estimated;
    return AppCard(
      key: ValueKey('session-${s.id}'),
      onTap: onTap,
      accentTone: s.status == ParkingSessionStatus.overstay ? StatusTone.danger : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: vehicleTypeIcon(s.vehicleType), tone: s.category.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VehiclePlate(number: s.vehicleNumber),
                    const SizedBox(height: AppSpacing.xs),
                    Text(subtitle, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Shrinks instead of overflowing with long labels or large text.
              Flexible(child: StatusChip(label: s.status.label, tone: s.status.tone, dense: true)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _Meta(
                icon: Icons.login_rounded,
                text: '${Formatters.smartDateTime(s.entryAt, now: now)}${s.entryGate == null ? '' : ' · ${s.entryGate!.name}'}',
              ),
              if (s.exitAt != null)
                _Meta(
                  icon: Icons.logout_rounded,
                  text: '${Formatters.smartDateTime(s.exitAt!, now: now)}${s.exitGate == null ? '' : ' · ${s.exitGate!.name}'}',
                )
              else
                _Meta(icon: Icons.timelapse_rounded, text: Formatters.duration(s.durationAt(now))),
              if (s.charges.finalAmount != null && s.charges.finalAmount!.isPositive)
                _Meta(icon: Icons.receipt_long_rounded, text: '${s.charges.finalAmount!.format()} · ${s.charges.paymentStatus.label}')
              else if (due != null && due.isPositive)
                _Meta(icon: Icons.payments_rounded, text: '${due.format()} due', tone: StatusTone.danger),
            ],
          ),
          if (trailing != null) ...[
            const SizedBox(height: AppSpacing.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.tone});

  final IconData icon;
  final String text;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = tone?.resolve(context).solid ?? theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconXs + 2, color: color),
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: tone == null ? null : color))),
      ],
    );
  }
}

/// Server-generated parking reminder.
class ParkingAlertCard extends StatelessWidget {
  const ParkingAlertCard({super.key, required this.alert, this.onTap});

  final ParkingAlert alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final banner = InlineBanner(
      title: alert.title,
      message: alert.message,
      tone: alert.severity.tone,
      icon: alert.type.icon,
    );
    if (onTap == null) return banner;
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, borderRadius: AppRadius.mdAll, child: banner),
    );
  }
}

/// Large selectable vehicle-type chips.
class VehicleTypeSelector extends StatelessWidget {
  const VehicleTypeSelector({super.key, required this.value, required this.onChanged, this.types = VehicleType.values});

  final VehicleType value;
  final ValueChanged<VehicleType> onChanged;
  final List<VehicleType> types;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final type in types)
          ChoiceChip(
            key: ValueKey('vehicle-type-${type.name}'),
            selected: type == value,
            onSelected: (_) => onChanged(type),
            avatar: Icon(type.icon, size: AppSizes.iconSm),
            label: Text(type.label),
          ),
      ],
    );
  }
}
