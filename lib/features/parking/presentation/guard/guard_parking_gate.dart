import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../guard/application/guard_providers.dart';
import '../shared/parking_widgets.dart';

/// Shows [child] only to guards with the `VEHICLE_ENTRY` permission; others
/// get a clear permission-denied screen. The backend enforces the same rule.
class GuardParkingGate extends ConsumerWidget {
  const GuardParkingGate({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(currentUserProvider)?.guard;
    if (guard == null) return const Scaffold(body: LoadingView());
    if (!guard.can(GuardPermission.vehicleEntry)) {
      return Scaffold(
        key: const ValueKey('parking-permission-denied'),
        appBar: AppBar(title: Text(title)),
        body: const PermissionDeniedView(),
      );
    }
    return child;
  }
}

/// Warns an off-duty guard; recording is refused by the backend until the
/// shift starts.
class OffDutyBanner extends ConsumerWidget {
  const OffDutyBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(currentUserProvider)?.guard;
    if (guard == null || guard.isOnDuty) return const SizedBox.shrink();
    final busy = ref.watch(dutyControllerProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: InlineBanner(
        title: "You're off duty",
        message: 'Start your shift before verifying vehicles or recording entries and exits.',
        tone: StatusTone.warning,
        icon: Icons.do_not_disturb_on_outlined,
        action: AppButton.tonal(
          label: 'Start shift',
          expand: false,
          isLoading: busy,
          onPressed: () => ref.read(dutyControllerProvider.notifier).setOnDuty(true),
        ),
      ),
    );
  }
}
