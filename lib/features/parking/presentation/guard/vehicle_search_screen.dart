import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/guard_parking.dart';
import '../../domain/parking_common.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';
import 'guard_parking_gate.dart';

/// Search by vehicle number, flat, slot or permit, with a resident / visitor
/// / society filter. Results contain only what security needs.
class VehicleSearchScreen extends StatelessWidget {
  const VehicleSearchScreen({super.key, this.initialCategory});

  final VehicleCategory? initialCategory;

  @override
  Widget build(BuildContext context) =>
      GuardParkingGate(title: 'Search vehicles', child: _SearchBody(initialCategory: initialCategory));
}

class _SearchBody extends ConsumerStatefulWidget {
  const _SearchBody({this.initialCategory});

  final VehicleCategory? initialCategory;

  @override
  ConsumerState<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends ConsumerState<_SearchBody> {
  late VehicleCategory? _category = widget.initialCategory;
  VehicleSearchField _by = VehicleSearchField.vehicle;
  String _query = '';

  bool get _societyMode =>
      _category == VehicleCategory.society ||
      _category == VehicleCategory.staff ||
      _category == VehicleCategory.service ||
      _category == VehicleCategory.emergency;

  String get _hint => switch (_by) {
        VehicleSearchField.vehicle => 'Vehicle number, e.g. MH12AB',
        VehicleSearchField.flat => 'Flat, e.g. A-1204',
        VehicleSearchField.slot => 'Slot, e.g. B1-012',
        VehicleSearchField.permit => 'Permit number, e.g. GW-RES-0142',
      };

  @override
  Widget build(BuildContext context) {
    final args = (query: _query, by: _by, category: _category);
    final results = ref.watch(vehicleSearchProvider(args));
    return Scaffold(
      appBar: AppBar(title: Text(_societyMode ? 'Society & staff vehicles' : 'Search vehicles')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                ChoiceChipBar<VehicleSearchField>(
                  options: const [
                    ChipOption(value: VehicleSearchField.vehicle, label: 'Vehicle no.', icon: Icons.pin_rounded),
                    ChipOption(value: VehicleSearchField.flat, label: 'Flat', icon: Icons.door_front_door_outlined),
                    ChipOption(value: VehicleSearchField.slot, label: 'Slot', icon: Icons.local_parking_rounded),
                    ChipOption(value: VehicleSearchField.permit, label: 'Permit', icon: Icons.confirmation_number_outlined),
                  ],
                  selected: _by,
                  onSelected: (value) => setState(() => _by = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSearchField(
                  key: const ValueKey('vehicle-search'),
                  hint: _hint,
                  autofocus: true,
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                ChoiceChipBar<VehicleCategory?>(
                  options: [
                    const ChipOption(value: null, label: 'All'),
                    for (final c in VehicleCategory.values) ChipOption(value: c, label: c.label, icon: c.icon),
                  ],
                  selected: _category,
                  onSelected: (value) => setState(() => _category = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: _query.trim().length < 2
                ? EmptyState(
                    icon: _societyMode ? Icons.apartment_rounded : Icons.search_rounded,
                    title: _societyMode ? 'Find a society or staff vehicle' : 'Search vehicles',
                    message: _societyMode
                        ? 'Type part of the number or permit (e.g. "MH12S" or "GW-STF"). Society, staff, service and '
                            'emergency vehicles are authorised by their permit.'
                        : 'Type at least 2 characters. Only details security needs are shown.',
                    tone: StatusTone.info,
                  )
                : results.when(
                    skipLoadingOnReload: true,
                    loading: () => const SkeletonList(),
                    error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(vehicleSearchProvider(args))),
                    data: (items) => items.isEmpty
                        ? const EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No vehicle found',
                            message: 'Check the number, or verify it at Vehicle Entry to see what the server says.',
                          )
                        : ListView.separated(
                            padding: AppSpacing.screenPadding,
                            itemCount: items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                            itemBuilder: (context, index) => _ResultCard(result: items[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final VehicleSearchResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = result;
    final permit = r.permit;
    final details = [
      if (r.description.isNotEmpty) r.description,
      if (r.ownerLabel != null) r.ownerLabel!,
      if (r.slot != null) 'Slot ${r.slot!.number}',
    ].join(' · ');
    return AppCard(
      key: ValueKey('search-${r.vehicleNumber}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: vehicleTypeIcon(r.vehicleType), tone: r.category.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VehiclePlate(number: r.vehicleNumber),
                    const SizedBox(height: AppSpacing.xs),
                    Text(details, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              StatusChip(label: r.category.label, tone: r.category.tone, icon: r.category.icon, dense: true),
              if (r.registrationStatus != null)
                StatusChip(label: r.registrationStatus!.label, tone: r.registrationStatus!.tone, dense: true),
              if (permit != null)
                StatusChip(
                  label: [
                    permit.permitNumber,
                    if (permit.validUntil != null) 'until ${Formatters.shortDate(permit.validUntil!)}',
                  ].join(' · '),
                  tone: permit.status?.tone ?? StatusTone.info,
                  icon: Icons.confirmation_number_outlined,
                  dense: true,
                ),
              StatusChip(
                label: r.insideNow ? 'Inside now' : 'Outside',
                tone: r.insideNow ? StatusTone.success : StatusTone.neutral,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (r.insideNow && r.activeSessionId != null)
            AppButton.tonal(
              label: 'Open session · exit',
              icon: Icons.logout_rounded,
              onPressed: () => context.push(AppRoutes.guardParkingSession(r.activeSessionId!)),
            )
          else
            AppButton.tonal(
              key: ValueKey('verify-${r.vehicleNumber}'),
              label: 'Verify for entry',
              icon: Icons.verified_user_rounded,
              onPressed: () => context.push(
                Uri(path: AppRoutes.guardVehicleEntry, queryParameters: {'vehicle': r.vehicleNumber}).toString(),
              ),
            ),
        ],
      ),
    );
  }
}
