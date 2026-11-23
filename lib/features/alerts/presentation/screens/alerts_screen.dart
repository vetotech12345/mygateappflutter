import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/emergency_alert_providers.dart';
import '../../domain/emergency_alert.dart';
import '../alert_ui.dart';

/// Every alert the user can see: the flat's for residents, the society's
/// for security. Open alerts carry a red accent.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentUserProvider)?.role ?? UserRole.unknown;
    final isGuard = role == UserRole.guard;
    final value = ref.watch(alertListProvider);
    final notifier = ref.read(alertListProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency alerts')),
      floatingActionButton: isGuard
          ? null
          : FloatingActionButton.extended(
              heroTag: 'raise-alert',
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              onPressed: () => context.push(AppRoutes.residentNewAlert),
              icon: const Icon(Icons.emergency_share_rounded),
              label: const Text('Raise alert'),
            ),
      body: PagedListView<EmergencyAlert>(
        value: value,
        onLoadMore: notifier.loadMore,
        onRefresh: notifier.refresh,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
        empty: EmptyState(
          icon: Icons.health_and_safety_outlined,
          tone: StatusTone.success,
          title: 'No emergency alerts',
          message: isGuard
              ? 'Alerts raised by residents appear here and on your home screen.'
              : 'In an emergency, raise an alert to reach security at every gate instantly.',
        ),
        itemBuilder: (context, alert) => AlertCard(
          alert: alert,
          forGuard: isGuard,
          onTap: () => context.push(AppRoutes.alertFor(role, alert.id)),
        ),
      ),
    );
  }
}
