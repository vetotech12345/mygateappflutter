import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/guard_providers.dart';
import '../widgets/guard_action_grid.dart';

/// "New Entry" tab: one tap to each gate workflow.
class GuardEntryHubScreen extends ConsumerWidget {
  const GuardEntryHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guard = ref.watch(currentUserProvider)?.guard;
    final dashboard = ref.watch(guardDashboardProvider).value;
    final busy = ref.watch(dutyControllerProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newEntryTitle)),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            if (guard != null && !guard.isOnDuty) ...[
              InlineBanner(
                title: l10n.offDutyTitle,
                message: l10n.offDutyMessage,
                tone: StatusTone.warning,
                icon: Icons.do_not_disturb_on_outlined,
                action: AppButton.tonal(
                  label: l10n.startShift,
                  expand: false,
                  isLoading: busy,
                  onPressed: () => ref.read(dutyControllerProvider.notifier).setOnDuty(true),
                ),
              ),
              Gaps.xl,
            ],
            SectionHeader(title: l10n.whatRecording),
            GuardActionGrid(data: dashboard),
            Gaps.xl,
            SectionHeader(title: l10n.preApprovedQuestion),
            QuickActionTile.large(
              icon: Icons.pin_rounded,
              label: l10n.verifyInviteCode,
              subtitle: l10n.verifyInviteCodeSub,
              tone: StatusTone.success,
              onTap: () => context.push(AppRoutes.guardVerifyPass),
            ),
          ],
        ),
      ),
    );
  }
}
