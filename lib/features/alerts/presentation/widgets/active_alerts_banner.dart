import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/layout.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/emergency_alert_providers.dart';
import '../../domain/emergency_alert.dart';
import '../alert_ui.dart';

/// Open emergency alerts pinned to the top of a dashboard. Renders nothing
/// when there are none.
///
/// Security polls for new alerts continuously (push may not be configured);
/// residents poll only while one of their alerts is open.
class ActiveAlertsBanner extends ConsumerStatefulWidget {
  const ActiveAlertsBanner({super.key, required this.role});

  final UserRole role;

  @override
  ConsumerState<ActiveAlertsBanner> createState() => _ActiveAlertsBannerState();
}

class _ActiveAlertsBannerState extends ConsumerState<ActiveAlertsBanner> {
  Timer? _poller;

  bool get _isGuard => widget.role == UserRole.guard;

  @override
  void initState() {
    super.initState();
    final interval = ref.read(appConfigProvider).approvalPollInterval;
    _poller = Timer.periodic(_isGuard ? interval * 2 : interval, (_) {
      if (!mounted) return;
      final hasOpen = ref.read(activeAlertsProvider).value?.isNotEmpty ?? false;
      if (_isGuard || hasOpen) ref.invalidate(activeAlertsProvider);
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(activeAlertsProvider).value ?? const <EmergencyAlert>[];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final shown = alerts.take(3).toList();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.emergency_share_rounded, color: theme.colorScheme.error, size: AppSizes.iconMd),
              Gaps.hSm,
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    context.l10n.activeEmergencies(alerts.length),
                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
                  ),
                ),
              ),
              if (alerts.length > shown.length)
                TextButton(onPressed: () => context.push(AppRoutes.alertsFor(widget.role)), child: Text(context.l10n.viewAll)),
            ],
          ),
          Gaps.sm,
          for (final alert in shown) ...[
            _AlertStrip(
              alert: alert,
              isGuard: _isGuard,
              onTap: () => context.push(AppRoutes.alertFor(widget.role, alert.id)),
            ),
            if (alert != shown.last) Gaps.sm,
          ],
        ],
      ),
    );
  }
}

class _AlertStrip extends StatelessWidget {
  const _AlertStrip({required this.alert, required this.isGuard, required this.onTap});

  final EmergencyAlert alert;
  final bool isGuard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // A new alert nobody has picked up yet is shown at full strength.
    final urgent = alert.status == AlertStatus.raised;
    final background = urgent ? scheme.error : scheme.errorContainer;
    final foreground = urgent ? scheme.onError : scheme.onErrorContainer;
    final subtitle = isGuard
        ? '${alert.status.guardLabel} · ${Formatters.relative(alert.raisedAt)}'
        : '${alert.status.label}${alert.acknowledgedBy == null ? '' : ' · ${alert.acknowledgedBy}'}';

    return Semantics(
      button: true,
      label: CurrentStrings.value.alertAtFlatSemantics(alert.category.title, alert.flat.label, subtitle),
      excludeSemantics: true,
      child: Material(
        key: ValueKey('active-alert-${alert.id}'),
        color: background,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Icon(alert.category.icon, color: foreground, size: AppSizes.iconLg),
                Gaps.hMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isGuard ? '${alert.category.title} · ${alert.flat.label}' : alert.category.title,
                        style: theme.textTheme.titleSmall?.copyWith(color: foreground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: foreground),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
