import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/empty_state.dart';
import 'app_routes.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: "This page doesn't exist or you don't have access to it.",
        actionLabel: 'Go to home',
        // The redirect sends signed-in users to their own dashboard.
        onAction: () => context.go(AppRoutes.splash),
      ),
    );
  }
}
