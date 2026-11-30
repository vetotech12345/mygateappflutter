import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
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
        title: context.l10n.pageNotFound,
        message: context.l10n.pageNotFoundMessage,
        actionLabel: context.l10n.goToHome,
        // The redirect sends signed-in users to their own dashboard.
        onAction: () => context.go(AppRoutes.splash),
      ),
    );
  }
}
