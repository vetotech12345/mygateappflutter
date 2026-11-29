import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import '../network/network_status.dart';
import '../utils/formatters.dart';
import 'layout.dart';
import 'status_tone.dart';

/// Strip above every screen while the phone is offline or lists are being
/// shown from the offline cache, with a Retry button. Screens below keep
/// working; they just show saved data and friendly errors.
class NetworkStatusBanner extends ConsumerWidget {
  const NetworkStatusBanner({super.key, required this.child});

  final Widget child;

  static String? messageFor(NetworkStatus status, AppLocalizations l10n) {
    final saved = status.showingSavedDataFrom;
    final time = saved == null ? null : Formatters.smartDateTime(saved);
    if (status.deviceOffline) return time == null ? l10n.offlineNoSaved : l10n.offlineShowingSaved(time);
    if (time != null) return l10n.serverUnreachableShowingSaved(time);
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(networkStatusProvider);
    final message = messageFor(status, context.l10n);
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: message == null
              ? const SizedBox(width: double.infinity)
              : _Strip(message: message, onRetry: () => ref.read(networkStatusProvider.notifier).retry()),
        ),
        Expanded(
          // The strip already sits under the status bar.
          child: message == null ? child : MediaQuery.removePadding(context: context, removeTop: true, child: child),
        ),
      ],
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = StatusTone.warning.resolve(context);
    return Material(
      key: const ValueKey('network-status-banner'),
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
            child: Row(
              children: [
                Icon(Icons.wifi_off_rounded, color: colors.foreground, size: AppSizes.iconMd),
                Gaps.hSm,
                Expanded(
                  child: Text(message, style: theme.textTheme.bodySmall?.copyWith(color: colors.foreground)),
                ),
                TextButton(
                  key: const ValueKey('network-status-retry'),
                  onPressed: onRetry,
                  style: TextButton.styleFrom(foregroundColor: colors.foreground),
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
