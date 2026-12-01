import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/floating_nav_bar.dart';
import '../../../l10n/l10n.dart';
import '../application/guard_providers.dart';

/// Bottom navigation for guards: Home | New Entry | History | Profile.
class GuardShell extends ConsumerWidget {
  const GuardShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(guardDashboardProvider).value?.pendingApprovalCount ?? 0;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        items: [
          FloatingNavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: context.l10n.navHome,
            badgeCount: pending,
          ),
          FloatingNavItem(icon: Icons.add_box_outlined, selectedIcon: Icons.add_box_rounded, label: context.l10n.navNewEntry),
          FloatingNavItem(icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long_rounded, label: context.l10n.navHistory),
          FloatingNavItem(icon: Icons.badge_outlined, selectedIcon: Icons.badge_rounded, label: context.l10n.navProfile),
        ],
      ),
    );
  }
}
