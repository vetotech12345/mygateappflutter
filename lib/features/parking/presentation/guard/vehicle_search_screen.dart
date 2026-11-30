import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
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
      GuardParkingGate(title: CurrentStrings.value.searchVehicles, child: _SearchBody(initialCategory: initialCategory));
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
        VehicleSearchField.vehicle => CurrentStrings.value.searchHintVehicle,
        VehicleSearchField.flat => CurrentStrings.value.searchHintFlat,
        VehicleSearchField.slot => CurrentStrings.value.searchHintSlot,
        VehicleSearchField.permit => CurrentStrings.value.searchHintPermit,
      };

  @override
  Widget build(BuildContext context) {
    final args = (query: _query, by: _by, category: _category);
    final results = ref.watch(vehicleSearchProvider(args));
    return Scaffold(
      appBar: AppBar(title: Text(_societyMode ? context.l10n.societyStaffVehicles : context.l10n.searchVehicles)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                ChoiceChipBar<VehicleSearchField>(
                  options: [
                    ChipOption(value: VehicleSearchField.vehicle, label: context.l10n.vehicleNo, icon: Icons.pin_rounded),
                    ChipOption(value: VehicleSearchField.flat, label: context.l10n.flat, icon: Icons.door_front_door_outlined),
                    ChipOption(value: VehicleSearchField.slot, label: context.l10n.slot, icon: Icons.local_parking_rounded),
                    ChipOption(value: VehicleSearchField.permit, label: context.l10n.permit, icon: Icons.confirmation_number_outlined),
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
                    ChipOption(value: null, label: context.l10n.all),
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
                    title: _societyMode ? context.l10n.findSocietyVehicle : context.l10n.searchVehicles,
                    message: _societyMode ? context.l10n.societySearchHelp : context.l10n.searchMinChars,
                    tone: StatusTone.info,
                  )
                : results.when(
                    skipLoadingOnReload: true,
                    loading: () => const SkeletonList(),
                    error: (error, _) => ErrorView(error: error, onRetry: () => ref.invalidate(vehicleSearchProvider(args))),
                    data: (items) => items.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: context.l10n.noVehicleFound,
                            message: context.l10n.checkNumberOrVerify,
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
      if (r.slot != null) CurrentStrings.value.slotNumber(r.slot!.number),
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
                    if (permit.validUntil != null) CurrentStrings.value.untilLower(Formatters.shortDate(permit.validUntil!)),
                  ].join(' · '),
                  tone: permit.status?.tone ?? StatusTone.info,
                  icon: Icons.confirmation_number_outlined,
                  dense: true,
                ),
              StatusChip(
                label: r.insideNow ? CurrentStrings.value.statInsideNow : CurrentStrings.value.staffOutside,
                tone: r.insideNow ? StatusTone.success : StatusTone.neutral,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (r.insideNow && r.activeSessionId != null)
            AppButton.tonal(
              label: CurrentStrings.value.openSessionExit,
              icon: Icons.logout_rounded,
              onPressed: () => context.push(AppRoutes.guardParkingSession(r.activeSessionId!)),
            )
          else
            AppButton.tonal(
              key: ValueKey('verify-${r.vehicleNumber}'),
              label: CurrentStrings.value.verifyForEntry,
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
