import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';

/// Digital parking permits to show at the gate.
class PermitsScreen extends ConsumerWidget {
  const PermitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permits = ref.watch(myParkingPermitsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Parking permits')),
      body: AsyncValueView<List<ParkingPermit>>(
        value: permits,
        onRetry: () => ref.invalidate(myParkingPermitsProvider),
        loading: const SkeletonList(),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.refresh(myParkingPermitsProvider.future),
          child: ContentContainer(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                const ParkingDemoBanner(),
                if (items.isEmpty)
                  const SizedBox(
                    height: AppSizes.illustrationHeight + AppSpacing.huge,
                    child: EmptyState(
                      icon: Icons.confirmation_number_outlined,
                      title: 'No permits yet',
                      message: 'Permits are issued by the society office when a slot or temporary parking is approved.',
                    ),
                  )
                else
                  for (final permit in items) ...[
                    PermitPass(permit: permit),
                    Gaps.lg,
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pass-style permit card. Security verifies the permit number with the
/// server; the card itself is not proof of authorisation.
class PermitPass extends StatelessWidget {
  const PermitPass({super.key, required this.permit});

  final ParkingPermit permit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final p = permit;
    final valid = p.isValidAt(DateTime.now());
    final validity = p.validUntil == null
        ? 'Valid from ${Formatters.date(p.validFrom)}'
        : '${Formatters.date(p.validFrom)} – ${Formatters.date(p.validUntil!)}';
    return Opacity(
      opacity: valid ? 1 : 0.72,
      child: Card(
        key: ValueKey('permit-${p.id}'),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(gradient: semantic.heroGradient),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.confirmation_number_rounded, color: semantic.onHero),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(p.type.label, style: theme.textTheme.titleSmall?.copyWith(color: semantic.onHero)),
                  ),
                  StatusChip(label: p.status.label, tone: p.status.tone, dense: true),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Permit number', style: theme.textTheme.bodySmall),
                  SelectableText(
                    p.permitNumber,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1.5),
                  ),
                  Gaps.md,
                  Row(
                    children: [
                      Icon(vehicleTypeIcon(p.vehicleType), size: AppSizes.iconMd),
                      const SizedBox(width: AppSpacing.sm),
                      VehiclePlate(number: p.vehicleNumber),
                    ],
                  ),
                  Gaps.md,
                  _line(context, Icons.person_outline_rounded, p.holderName),
                  if (p.slot != null || p.area != null)
                    _line(
                      context,
                      Icons.local_parking_rounded,
                      p.slot?.label ?? p.area!.name,
                    ),
                  _line(context, Icons.event_available_rounded, validity),
                  if (p.issuedBy != null) _line(context, Icons.verified_outlined, 'Issued by ${p.issuedBy}'),
                  if (p.conditions.isNotEmpty) ...[
                    Gaps.sm,
                    for (final condition in p.conditions)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxs),
                        child: Text('• $condition', style: theme.textTheme.bodySmall),
                      ),
                  ],
                  if (p.status == PermitStatus.pendingPayment) ...[
                    Gaps.sm,
                    Text(
                      'Pay at the society office to activate this permit.',
                      style: theme.textTheme.bodySmall?.copyWith(color: StatusTone.warning.resolve(context).solid),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconSm, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      );
}
