import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: Badge.count(count: pending, isLabelVisible: pending > 0, child: const Icon(Icons.home_outlined)),
            selectedIcon: Badge.count(count: pending, isLabelVisible: pending > 0, child: const Icon(Icons.home_rounded)),
            label: context.l10n.navHome,
          ),
          NavigationDestination(icon: const Icon(Icons.add_box_outlined), selectedIcon: const Icon(Icons.add_box_rounded), label: context.l10n.navNewEntry),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), selectedIcon: const Icon(Icons.receipt_long_rounded), label: context.l10n.navHistory),
          NavigationDestination(icon: const Icon(Icons.badge_outlined), selectedIcon: const Icon(Icons.badge_rounded), label: context.l10n.navProfile),
        ],
      ),
    );
  }
}
