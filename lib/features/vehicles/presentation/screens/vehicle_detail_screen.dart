import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../parking/domain/parking_models.dart';
import '../../../parking/presentation/shared/parking_ui.dart';
import '../../../parking/presentation/shared/parking_widgets.dart';
import '../../application/vehicle_providers.dart';
import '../../domain/vehicle.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(vehicleDetailProvider(vehicleId));
    final vehicle = value.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle'),
        actions: [
          if (vehicle != null && vehicle.isActive)
            IconButton(
              tooltip: 'Edit vehicle',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoutes.residentEditVehicle(vehicle.id)),
            ),
        ],
      ),
      body: AsyncValueView<Vehicle>(
        value: value,
        onRetry: () => ref.invalidate(vehicleDetailProvider(vehicleId)),
        data: (vehicle) => RefreshIndicator(
          onRefresh: () => ref.refresh(vehicleDetailProvider(vehicleId).future),
          child: ContentContainer(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                const ParkingDemoBanner(),
                _VehicleHeader(vehicle: vehicle),
                Gaps.xl,
                const SectionHeader(title: 'Registration'),
                _RegistrationCard(vehicle: vehicle),
                Gaps.xl,
                const SectionHeader(title: 'Parking'),
                InfoGroup(children: [
                  InfoRow(
                    icon: Icons.local_parking_rounded,
                    label: 'Assigned slot',
                    value: vehicle.assignedSlot?.label ?? 'No slot assigned',
                  ),
                  InfoRow(icon: Icons.door_front_door_outlined, label: 'Flat', value: vehicle.flat.label),
                  if (vehicle.society != null)
                    InfoRow(icon: Icons.apartment_rounded, label: 'Society', value: vehicle.society!.name),
                ]),
                Gaps.xl,
                _VehicleActions(vehicle: vehicle),
                Gaps.xl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleHeader extends StatelessWidget {
  const _VehicleHeader({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = vehicle;
    return AppCard(
      child: Column(
        children: [
          ToneIcon(icon: v.vehicleType.icon, tone: v.status.tone, size: AppSizes.avatarLg),
          Gaps.md,
          VehiclePlate(number: v.registrationNumber, large: true),
          Gaps.sm,
          Text(
            [v.vehicleType.label, if (v.description.isNotEmpty) v.description].join(' · '),
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (v.ownerName != null) Text('Registered by ${v.ownerName}', style: theme.textTheme.bodySmall),
          Gaps.md,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.center,
            children: [
              StatusChip(label: v.status.label, tone: v.status.tone, icon: v.status.icon),
              if (!v.isActive) const StatusChip(label: 'Inactive', tone: StatusTone.neutral),
            ],
          ),
        ],
      ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final registration = vehicle.registration;
    final remarks = registration.remarks;
    final explainer = switch (registration.status) {
      VehicleRegistrationStatus.notSubmitted => 'Saved as a draft. Send it for approval so security recognises it.',
      VehicleRegistrationStatus.pending => 'The society office is verifying ownership. You will be notified.',
      VehicleRegistrationStatus.approved => 'Verified by the society office.',
      VehicleRegistrationStatus.rejected => 'Fix the details and send it again.',
      VehicleRegistrationStatus.suspended => 'Parking privileges are suspended. Contact the society office.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (remarks != null) ...[
          InlineBanner(
            title: registration.status.label,
            message: remarks,
            tone: registration.status.tone,
            icon: registration.status.icon,
          ),
          Gaps.md,
        ],
        InfoGroup(children: [
          InfoRow(icon: registration.status.icon, label: 'Status', value: '${registration.status.label}. $explainer'),
          if (registration.submittedAt != null)
            InfoRow(
              icon: Icons.send_outlined,
              label: 'Submitted',
              value: Formatters.smartDateTime(registration.submittedAt!),
            ),
          if (registration.reviewedAt != null)
            InfoRow(
              icon: Icons.fact_check_outlined,
              label: 'Reviewed',
              value: [Formatters.smartDateTime(registration.reviewedAt!), ?registration.reviewedBy].join(' · '),
            ),
        ]),
      ],
    );
  }
}

class _VehicleActions extends ConsumerWidget {
  const _VehicleActions({required this.vehicle});

  final Vehicle vehicle;

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(vehicleActionsProvider).submitForApproval(vehicle.id);
      if (context.mounted) context.showMessage('Sent to the society office for approval.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  Future<void> _setActive(BuildContext context, WidgetRef ref, bool active) async {
    final confirmed = await showConfirmDialog(
      context,
      title: active ? 'Reactivate vehicle?' : 'Deactivate vehicle?',
      message: active
          ? '${vehicle.displayNumber} will be usable again once the society office confirms it.'
          : 'Security will stop allowing ${vehicle.displayNumber} as a resident vehicle. Its history is kept.',
      confirmLabel: active ? 'Reactivate' : 'Deactivate',
      destructive: !active,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(vehicleActionsProvider).update(vehicle.id, VehicleUpdate(isActive: active));
      if (context.mounted) context.showMessage(active ? 'Vehicle reactivated.' : 'Vehicle deactivated.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(vehicleBusyProvider).contains('vehicle-${vehicle.id}');
    final v = vehicle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (v.canSubmitForApproval) ...[
          AppButton(
            key: const ValueKey('submit-vehicle'),
            label: v.status == VehicleRegistrationStatus.rejected ? 'Send for approval again' : 'Request registration approval',
            icon: Icons.send_rounded,
            isLoading: busy,
            onPressed: () => _submit(context, ref),
          ),
          Gaps.md,
        ],
        if (v.isApproved && v.assignedSlot == null) ...[
          AppButton.tonal(
            label: 'Request a parking slot',
            icon: Icons.add_road_rounded,
            onPressed: () => context.push(Uri(
              path: AppRoutes.residentNewParkingRequest,
              queryParameters: {'type': ParkingRequestType.additionalSlot.name, 'vehicleId': v.id},
            ).toString()),
          ),
          Gaps.md,
        ],
        AppButton.outlined(
          label: 'View parking history',
          icon: Icons.history_rounded,
          onPressed: () => context.push(
            Uri(path: AppRoutes.residentParkingHistory, queryParameters: {'vehicleId': v.id}).toString(),
          ),
        ),
        Gaps.md,
        if (v.status != VehicleRegistrationStatus.suspended)
          AppButton.text(
            label: v.isActive ? 'Deactivate vehicle' : 'Reactivate vehicle',
            icon: v.isActive ? Icons.remove_circle_outline_rounded : Icons.restart_alt_rounded,
            isLoading: busy,
            onPressed: () => _setActive(context, ref, !v.isActive),
          ),
      ],
    );
  }
}
