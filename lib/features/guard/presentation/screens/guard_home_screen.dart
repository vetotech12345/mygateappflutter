import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/activity_tile.dart';
import '../../../../shared/widgets/demo_mode_badge.dart';
import '../../../alerts/presentation/widgets/active_alerts_banner.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../application/guard_providers.dart';
import '../../domain/guard_dashboard.dart';
import '../widgets/duty_status_card.dart';
import '../widgets/guard_action_grid.dart';

class GuardHomeScreen extends ConsumerWidget {
  const GuardHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final guard = user?.guard;
    if (user == null || guard == null) return const Scaffold(body: LoadingView());
    final dashboard = ref.watch(guardDashboardProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(guardDashboardProvider.future),
        edgeOffset: AppSizes.avatarXl,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _GuardHeader(user: user, guard: guard)),
            SliverToBoxAdapter(
              child: ContentContainer(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ActiveAlertsBanner(role: UserRole.guard),
                      DutyStatusCard(guard: guard),
                      Gaps.xl,
                      AsyncValueView<GuardDashboard>(
                        value: dashboard,
                        onRetry: () => ref.invalidate(guardDashboardProvider),
                        loading: const SizedBox(height: AppSizes.illustrationHeight, child: LoadingView()),
                        data: (data) => _GuardDashboardBody(data: data),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuardHeader extends StatelessWidget {
  const _GuardHeader({required this.user, required this.guard});

  final AppUser user;
  final GuardProfile guard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    return GradientHeader(
      child: ContentContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(context.l10n), style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHeroMuted)),
                      Text(user.displayName, style: theme.textTheme.headlineSmall?.copyWith(color: semantic.onHero)),
                    ],
                  ),
                ),
                NotificationBell(color: semantic.onHero),
              ],
            ),
            Gaps.lg,
            Semantics(
              button: true,
              label: context.l10n.societyDetailsLabel(guard.society.name),
              excludeSemantics: true,
              child: InkWell(
                key: const ValueKey('guard-society-link'),
                onTap: () => context.push(AppRoutes.guardSociety),
                borderRadius: AppRadius.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Icon(Icons.apartment_rounded, size: AppSizes.iconSm, color: semantic.onHeroMuted),
                      Gaps.hSm,
                      Expanded(
                        child: Text(guard.society.name, style: theme.textTheme.titleSmall?.copyWith(color: semantic.onHero)),
                      ),
                      Icon(Icons.chevron_right_rounded, size: AppSizes.iconMd, color: semantic.onHeroMuted),
                    ],
                  ),
                ),
              ),
            ),
            Gaps.md,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                HeroPill(label: guard.gate.name, icon: Icons.sensor_door_outlined),
                HeroPill(label: guard.isOnDuty ? context.l10n.onDuty : context.l10n.offDuty, icon: Icons.schedule_rounded),
                const DemoModeBadge(onGradient: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GuardDashboardBody extends StatelessWidget {
  const _GuardDashboardBody({required this.data});

  final GuardDashboard data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String approvals(String tab) => Uri(path: AppRoutes.guardApprovals, queryParameters: {'tab': tab}).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.todayAtGate),
        StatGrid(minTileWidth: AppSizes.statTileMinWidthCompact, children: [
          StatTile(
            icon: Icons.people_alt_outlined,
            value: '${data.todayVisitorCount}',
            label: l10n.statTodayVisitors,
            onTap: () => context.go(AppRoutes.guardHistory),
          ),
          StatTile(
            icon: Icons.hourglass_top_rounded,
            value: '${data.pendingApprovalCount}',
            label: l10n.statPendingApprovals,
            tone: StatusTone.warning,
            onTap: () => context.push(approvals('pending')),
          ),
          StatTile(
            icon: Icons.how_to_reg_outlined,
            value: '${data.approvedWaitingCount}',
            label: l10n.statApprovedVisitors,
            tone: StatusTone.success,
            onTap: () => context.push(approvals('approved')),
          ),
          StatTile(
            icon: Icons.meeting_room_outlined,
            value: '${data.insideNowCount}',
            label: l10n.statInsideNow,
            tone: StatusTone.primary,
            onTap: () => context.push(AppRoutes.guardVisitorsInside),
          ),
          StatTile(
            icon: Icons.local_shipping_outlined,
            value: '${data.deliveriesTodayCount}',
            label: l10n.statDeliveryEntries,
            tone: StatusTone.info,
            onTap: () => context.go(AppRoutes.guardHistory),
          ),
          StatTile(
            icon: Icons.cleaning_services_outlined,
            value: '${data.staffInsideCount}',
            label: l10n.statStaffInside,
            tone: StatusTone.highlight,
            onTap: () => context.push(AppRoutes.guardStaff),
          ),
        ]),
        Gaps.xxl,
        SectionHeader(title: l10n.quickActions),
        GuardActionGrid(data: data),
        Gaps.xxl,
        SectionHeader(title: l10n.recentActivity, actionLabel: l10n.historyAction, onAction: () => context.go(AppRoutes.guardHistory)),
        ActivityCard(items: data.recentActivity, role: UserRole.guard),
      ],
    );
  }
}

String _greeting(AppLocalizations l10n, {DateTime? now}) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return l10n.greetingMorning;
  if (hour < 17) return l10n.greetingAfternoon;
  return l10n.greetingEvening;
}
