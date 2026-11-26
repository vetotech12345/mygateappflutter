import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/widgets/activity_tile.dart';
import '../../../../shared/widgets/demo_mode_badge.dart';
import '../../../alerts/presentation/widgets/active_alerts_banner.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../deliveries/presentation/widgets/delivery_card.dart';
import '../../../kid_pass/presentation/widgets/kids_out_banner.dart';
import '../../../notices/presentation/widgets/notice_card.dart';
import '../../../notifications/presentation/widgets/notification_bell.dart';
import '../../../parking/presentation/resident/parking_home_card.dart';
import '../../../visitors/presentation/widgets/visitor_card.dart';
import '../../../visitors/presentation/widgets/visitor_decision_buttons.dart';
import '../../application/resident_providers.dart';
import '../../domain/resident_dashboard.dart';

class ResidentHomeScreen extends ConsumerWidget {
  const ResidentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final dashboard = ref.watch(residentDashboardProvider);
    if (user == null || user.resident == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(residentDashboardProvider.future),
        edgeOffset: AppSizes.avatarXl,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _ResidentHeader(user: user)),
            SliverToBoxAdapter(
              child: ContentContainer(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xxl),
                  child: AsyncValueView<ResidentDashboard>(
                    value: dashboard,
                    onRetry: () => ref.invalidate(residentDashboardProvider),
                    loading: const SizedBox(height: AppSizes.illustrationHeight, child: LoadingView(message: 'Loading your dashboard…')),
                    data: (data) => _DashboardBody(data: data),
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

class _ResidentHeader extends StatelessWidget {
  const _ResidentHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final resident = user.resident!;
    final flat = resident.primaryFlat;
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
                      Text(Formatters.greeting(), style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHeroMuted)),
                      Text(
                        user.displayName,
                        style: theme.textTheme.headlineSmall?.copyWith(color: semantic.onHero),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _SosButton(onTap: () => context.push(AppRoutes.residentNewAlert)),
                Gaps.hSm,
                NotificationBell(color: semantic.onHero),
                Gaps.hSm,
                Semantics(
                  button: true,
                  label: 'Open profile',
                  child: InkWell(
                    onTap: () => context.go(AppRoutes.residentProfile),
                    customBorder: const CircleBorder(),
                    child: AppAvatar(name: user.displayName, imageUrl: user.avatarUrl, size: AppSizes.avatarSm + 4),
                  ),
                ),
              ],
            ),
            Gaps.lg,
            Semantics(
              button: true,
              label: '${resident.society.name}, society details',
              excludeSemantics: true,
              child: InkWell(
                key: const ValueKey('resident-society-link'),
                onTap: () => context.push(AppRoutes.residentSociety),
                borderRadius: AppRadius.smAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Icon(Icons.apartment_rounded, size: AppSizes.iconSm, color: semantic.onHeroMuted),
                      Gaps.hSm,
                      Expanded(
                        child: Text(resident.society.name, style: theme.textTheme.titleSmall?.copyWith(color: semantic.onHero)),
                      ),
                      if (user.hasMultipleSocieties)
                        Icon(Icons.swap_horiz_rounded, size: AppSizes.iconSm, color: semantic.onHeroMuted),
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
                HeroPill(label: flat.towerLabel, icon: Icons.domain_rounded),
                HeroPill(label: 'Flat ${flat.number}', icon: Icons.door_front_door_outlined),
                const DemoModeBadge(onGradient: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Red SOS shortcut in the dashboard header.
class _SosButton extends StatelessWidget {
  const _SosButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Raise an emergency alert',
      child: Semantics(
        button: true,
        label: 'Raise an emergency alert',
        excludeSemantics: true,
        child: Material(
          key: const ValueKey('resident-sos'),
          color: scheme.error,
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget - 8, minWidth: AppSizes.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.emergency_share_rounded, color: scheme.onError, size: AppSizes.iconSm),
                    const SizedBox(width: AppSpacing.xs),
                    Text('SOS', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onError)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.data});

  final ResidentDashboard data;

  @override
  Widget build(BuildContext context) {
    final waiting = [...data.pendingVisitors.take(3)];
    final waitingDeliveries = [...data.pendingDeliveries.take(2)];
    final waitingCount = data.pendingVisitors.length + data.pendingDeliveries.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ActiveAlertsBanner(role: UserRole.resident),
        const KidsOutBanner(),
        if (waitingCount > 0) ...[
          SectionHeader(
            title: 'Waiting for you',
            subtitle: '${Formatters.plural(waitingCount, 'request')} at the gate',
            actionLabel: data.pendingVisitors.length > 3 ? 'View all' : null,
            onAction: () => context.go(Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': 'pending'}).toString()),
          ),
          for (final visitor in waiting) ...[
            VisitorCard(
              visitor: visitor,
              highlightPending: true,
              onTap: () => context.push(AppRoutes.residentVisitor(visitor.id)),
              actions: VisitorDecisionButtons(visitor: visitor),
            ),
            Gaps.md,
          ],
          for (final delivery in waitingDeliveries) ...[
            DeliveryCard(
              delivery: delivery,
              onTap: () => context.push(AppRoutes.residentDelivery(delivery.id)),
              actions: DeliveryDecisionButtons(delivery: delivery),
            ),
            Gaps.md,
          ],
          Gaps.md,
        ],
        const SectionHeader(title: "Today's activity"),
        StatGrid(children: [
          StatTile(
            icon: Icons.people_alt_outlined,
            value: '${data.todayVisitorCount}',
            label: 'Visitors today',
            onTap: () => context.go(Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': 'history'}).toString()),
          ),
          StatTile(
            icon: Icons.login_rounded,
            value: '${data.insideNowCount}',
            label: 'Visitors inside now',
            tone: StatusTone.success,
            onTap: () => context.go(Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': 'history'}).toString()),
          ),
          StatTile(
            icon: Icons.local_shipping_outlined,
            value: '${data.todayDeliveryCount}',
            label: 'Deliveries today',
            tone: StatusTone.info,
            onTap: () => context.push(AppRoutes.residentDeliveries),
          ),
          StatTile(
            icon: Icons.cleaning_services_outlined,
            value: '${data.staffInsideCount}',
            label: 'Staff inside',
            tone: StatusTone.highlight,
            onTap: () => context.push(AppRoutes.residentStaff),
          ),
        ]),
        Gaps.xxl,
        const SectionHeader(title: 'Quick actions'),
        _QuickActions(data: data),
        Gaps.xxl,
        const ResidentParkingCard(),
        SectionHeader(
          title: 'Recent activity',
          actionLabel: 'See all',
          onAction: () => context.go(AppRoutes.residentActivity),
        ),
        ActivityCard(items: data.recentActivity, role: UserRole.resident),
        Gaps.xxl,
        SectionHeader(
          title: 'Society announcements',
          subtitle: data.unreadNoticeCount > 0 ? '${data.unreadNoticeCount} unread' : null,
          actionLabel: 'View all',
          onAction: () => context.push(AppRoutes.residentNotices),
        ),
        if (data.latestNotices.isEmpty)
          const ActivityCard(items: [], role: UserRole.resident, emptyMessage: 'No announcements yet.')
        else
          for (final notice in data.latestNotices) ...[
            NoticeCard(notice: notice, compact: true, onTap: () => context.push(AppRoutes.residentNotice(notice.id))),
            Gaps.md,
          ],
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.data});

  final ResidentDashboard data;

  @override
  Widget build(BuildContext context) {
    String visitorsTab(String tab) => Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': tab}).toString();
    final actions = [
      QuickActionTile(
        icon: Icons.how_to_reg_outlined,
        label: 'Approve Visitor',
        badgeCount: data.pendingVisitors.length,
        tone: StatusTone.warning,
        onTap: () => context.go(visitorsTab('pending')),
      ),
      QuickActionTile(
        icon: Icons.person_add_alt_1_outlined,
        label: 'Invite Visitor',
        onTap: () => context.push(AppRoutes.residentInvite),
      ),
      QuickActionTile(
        icon: Icons.local_shipping_outlined,
        label: 'Deliveries',
        badgeCount: data.pendingDeliveries.length,
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.residentDeliveries),
      ),
      QuickActionTile(
        icon: Icons.cleaning_services_outlined,
        label: 'Domestic Help',
        tone: StatusTone.highlight,
        onTap: () => context.push(AppRoutes.residentStaff),
      ),
      QuickActionTile(
        icon: Icons.build_circle_outlined,
        label: 'Complaints',
        badgeCount: data.openComplaintCount,
        tone: StatusTone.danger,
        onTap: () => context.push(AppRoutes.residentComplaints),
      ),
      QuickActionTile(
        icon: Icons.campaign_outlined,
        label: 'Society Notices',
        badgeCount: data.unreadNoticeCount,
        tone: StatusTone.success,
        onTap: () => context.push(AppRoutes.residentNotices),
      ),
      QuickActionTile(
        icon: Icons.history_rounded,
        label: 'Visitor History',
        tone: StatusTone.neutral,
        onTap: () => context.go(visitorsTab('history')),
      ),
      QuickActionTile(
        key: const ValueKey('quick-view-more'),
        icon: Icons.apps_rounded,
        label: 'View More',
        tone: StatusTone.neutral,
        onTap: () => context.push(AppRoutes.residentServices),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > AppSizes.maxContentWidth - AppSpacing.huge ? 8 : 4;
            final width = constraints.maxWidth / columns;
            return Wrap(
              runSpacing: AppSpacing.sm,
              children: [for (final action in actions) SizedBox(width: width, child: action)],
            );
          },
        ),
      ),
    );
  }
}
