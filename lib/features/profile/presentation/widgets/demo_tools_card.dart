import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../mock/mock_emergency_alerts.dart';
import '../../../../mock/mock_gate_passes.dart';
import '../../../../mock/mock_home_setup.dart';
import '../../../../mock/mock_kid_passes.dart';
import '../../../../mock/mock_parking_office.dart';
import '../../../../mock/mock_providers.dart';
import '../../../../mock/mock_simulator.dart';
import '../../../../shared/services/live_refresh.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../vehicles/domain/vehicle_number.dart';

/// DEVELOPMENT ONLY. Triggers mock-backend events so notifications and
/// approval flows can be tried on one device. Hidden in real-API builds.
class DemoToolsCard extends ConsumerWidget {
  const DemoToolsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockData) return const SizedBox.shrink();
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final backend = ref.watch(mockBackendProvider);
    final theme = Theme.of(context);

    void run(String done, void Function() action) {
      try {
        action();
        ref.read(liveRefreshProvider.notifier).bump();
        context.showMessage(done);
      } catch (error) {
        context.showError(error);
      }
    }

    final flat = user.resident?.primaryFlat;
    final gate = user.guard?.gate;
    final tools = <(IconData, String, String, void Function())>[
      if (flat != null) ...[
        (Icons.person_pin_circle_outlined, 'Visitor arrives at the gate', 'Sends you an approval request', () => run('A visitor is waiting at the gate.', () => backend.simulateVisitorAtGate(flat))),
        (Icons.delivery_dining_outlined, 'Food delivery arrives', 'Needs your approval', () => run('A delivery is waiting.', () => backend.simulateDeliveryAtGate(flat))),
        (Icons.cleaning_services_outlined, 'Domestic help checks in', 'Arrival notification', () => run('Staff checked in.', () => backend.simulateStaffArrival(flat))),
        (Icons.build_circle_outlined, 'Society office updates a complaint', 'Moves it to the next status', () => run('Complaint updated.', () => backend.simulateComplaintUpdate(flat))),
        (Icons.campaign_outlined, 'New society notice', 'Announcement notification', () => run('Notice published.', backend.simulateNotice)),
        (Icons.health_and_safety_outlined, 'Security resolves your alert', 'Closes your flat\'s active emergency alert', () => run('Security resolved your alert.', () => backend.simulateSecurityResolves(flat))),
        (Icons.inventory_2_outlined, 'Security checks your gate pass', 'Lets out the items of a pass valid now', () => run('Security let your items out.', () => backend.simulateSecurityGatePassCheck(user.resident?.flats ?? [flat]))),
        (Icons.child_care_outlined, 'Security records your child at the gate', 'Exit on a pass valid now, or the return', () => run('Security updated the kid exit pass.', () => backend.simulateSecurityKidUpdate(user.resident?.flats ?? [flat]))),
        (Icons.local_parking_outlined, 'Society office reviews parking', 'Decides your pending vehicles and parking requests', () => run('Parking items reviewed by the society office.', () {
          backend.simulateParkingOfficeReview(user.currentSocietyId, user.resident?.flats ?? const []);
        })),
      ],
      if (gate != null) ...[
        (Icons.emergency_share_outlined, 'Resident raises an emergency', 'Opens the full-screen alert', () => run('Emergency alert received.', backend.simulateEmergencyAlert)),
        (Icons.inventory_2_outlined, 'Resident creates a gate pass', 'Gives you a code to check', () {
          try {
            final pass = backend.simulateGatePass();
            ref.read(liveRefreshProvider.notifier).bump();
            context.showMessage('Gate pass for ${pass.flat.label}: code ${pass.code}. Check it under Gate Pass.');
          } catch (error) {
            context.showError(error);
          }
        }),
        (Icons.child_care_outlined, 'Parent creates a kid exit pass', 'A child may leave now (see Kid Exit)', () => run('New kid exit pass. See Kid Exit.', backend.simulateKidPass)),
        (Icons.thumb_up_alt_outlined, 'Resident approves a visitor', 'Oldest pending request at your gate', () => run('Resident approved a visitor.', () => backend.simulateResidentResponse(gate))),
        (Icons.thumb_down_alt_outlined, 'Resident rejects a visitor', 'Oldest pending request at your gate', () => run('Resident rejected a visitor.', () => backend.simulateResidentResponse(gate, approve: false))),
        (Icons.directions_car_outlined, 'Resident books visitor parking', 'Gives you a visitor car number to verify', () {
          try {
            final number = backend.simulateVisitorParkingBooking();
            ref.read(liveRefreshProvider.notifier).bump();
            context.showMessage('Visitor car ${VehicleNumber.display(number)} is expected. Verify it at Vehicle Entry.');
          } catch (error) {
            context.showError(error);
          }
        }),
      ],
      if (backend.homeRequests.any((r) => r.userId == user.id && r.request.isPending)) ...[
        (Icons.verified_outlined, 'Society office approves your flat', 'Approves your waiting Add Home requests', () {
          run('The society office approved your flat.', () => backend.decideMyHomeRequests(approve: true));
          ref.read(authControllerProvider.notifier).refreshUser();
        }),
        (Icons.block_outlined, 'Society office rejects your flat', 'Rejects your waiting Add Home requests', () {
          run('The society office did not approve your flat.', () => backend.decideMyHomeRequests(approve: false));
          ref.read(authControllerProvider.notifier).refreshUser();
        }),
      ],
    ];
    if (tools.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      accentTone: StatusTone.highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppSpacing.screenHorizontal,
            child: Row(
              children: [
                Expanded(child: Text('Demo tools', style: theme.textTheme.titleSmall)),
                const StatusChip(label: 'Mock data only', tone: StatusTone.highlight, dense: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
            child: Text(
              user.role == UserRole.guard
                  ? 'Simulate residents responding to your gate requests.'
                  : 'Simulate what security staff and the society office would do.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          for (final (icon, title, subtitle, onTap) in tools)
            ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(subtitle), onTap: onTap, dense: true),
        ],
      ),
    );
  }
}
