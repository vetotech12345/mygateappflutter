import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/floating_nav_bar.dart';
import '../application/resident_providers.dart';

/// Bottom navigation for residents: Home | Visitors | Activity | Profile.
class ResidentShell extends ConsumerWidget {
  const ResidentShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(residentDashboardProvider).value?.pendingVisitors.length ?? 0;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) =>
            navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        items: [
          const FloatingNavItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Home'),
          FloatingNavItem(
            icon: Icons.people_outline_rounded,
            selectedIcon: Icons.people_rounded,
            label: 'Visitors',
            badgeCount: pending,
          ),
          const FloatingNavItem(icon: Icons.history_rounded, selectedIcon: Icons.history_toggle_off_rounded, label: 'Activity'),
          const FloatingNavItem(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: 'Profile'),
        ],
      ),
    );
  }
}
