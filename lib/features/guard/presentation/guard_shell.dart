import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
            label: 'Home',
          ),
          const NavigationDestination(icon: Icon(Icons.add_box_outlined), selectedIcon: Icon(Icons.add_box_rounded), label: 'New Entry'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'History'),
          const NavigationDestination(icon: Icon(Icons.badge_outlined), selectedIcon: Icon(Icons.badge_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
