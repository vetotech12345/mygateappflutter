import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../profile/presentation/widgets/demo_tools_card.dart';
import '../../application/home_setup_providers.dart';
import '../../domain/home_setup.dart';
import '../home_setup_widgets.dart';

/// My homes: every flat of the user with its approval status, and Add
/// Flat/Villa/Office. It is the whole app for someone without an approved
/// flat; it switches to the resident home as soon as a flat is approved.
class MyHomesScreen extends ConsumerStatefulWidget {
  const MyHomesScreen({super.key});

  /// How often a waiting request is checked while this screen is open (a
  /// push also refreshes it at once).
  static const pollInterval = Duration(seconds: 30);

  @override
  ConsumerState<MyHomesScreen> createState() => _MyHomesScreenState();
}

class _MyHomesScreenState extends ConsumerState<MyHomesScreen> {
  Timer? _poll;
  String? _cancelling;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(MyHomesScreen.pollInterval, (_) {
      final waiting = ref.read(myHomesProvider).value?.any((h) => h.isPending) ?? false;
      if (waiting) ref.read(homeSetupActionsProvider).refresh();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _cancel(HomeRequest home) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Withdraw request?',
      message: 'The society office will no longer see your request for ${home.flat.label}.',
      confirmLabel: 'Withdraw',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _cancelling = home.id);
    try {
      await ref.read(homeSetupActionsProvider).cancel(home.id);
      if (mounted) context.showMessage('Request withdrawn.');
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _cancelling = null);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You can sign in again with your mobile number.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final needsHome = user?.needsHome ?? true;
    final homes = ref.watch(myHomesProvider);

    // A flat was approved while this screen was the whole app: open the home.
    ref.listen(currentUserProvider, (previous, next) {
      if (previous?.needsHome == true && next != null && !next.needsHome) {
        context.showMessage('Your flat is approved. Welcome!');
        context.go(AppRoutes.landingFor(next));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(needsHome ? 'Welcome to ${AppConstants.appName}' : 'My homes'),
        automaticallyImplyLeading: !needsHome,
        actions: [
          if (needsHome)
            PopupMenuButton<String>(
              key: const ValueKey('my-homes-menu'),
              onSelected: (value) => switch (value) {
                'profile' => context.push(AppRoutes.editProfile),
                'notifications' => context.push(AppRoutes.notifications),
                _ => _logout(),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'profile', child: Text('Account Information')),
                PopupMenuItem(value: 'notifications', child: Text('Notifications')),
                PopupMenuItem(value: 'logout', child: Text('Log out')),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(homeSetupActionsProvider).refresh(),
        child: ContentContainer(
          child: AsyncValueView<List<HomeRequest>>(
            value: homes,
            onRetry: () => ref.invalidate(myHomesProvider),
            data: (list) => ListView(
              padding: AppSpacing.screenPadding,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (list.isEmpty) ...[
                  _Welcome(name: user?.displayName),
                  Gaps.xl,
                ] else ...[
                  if (needsHome && list.any((h) => h.isPending)) ...[
                    const InlineBanner(
                      tone: StatusTone.warning,
                      icon: Icons.hourglass_top_rounded,
                      title: 'Waiting for approval',
                      message: 'Your society office checks every request. You will get a notification as soon as '
                          'your flat is approved, and the app will open your home.',
                    ),
                    Gaps.lg,
                  ],
                  for (final home in list) ...[
                    HomeRequestCard(
                      home: home,
                      busy: _cancelling == home.id,
                      onCancel: () => _cancel(home),
                    ),
                    Gaps.md,
                  ],
                  Gaps.sm,
                ],
                AppButton(
                  key: const ValueKey('add-home'),
                  label: 'Add Flat/Villa/Office',
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.addHome),
                ),
                if (needsHome) ...[
                  Gaps.md,
                  Text(
                    'Your flat details are checked by your society office before you can approve visitors, '
                    'see notices and use the rest of the app.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
                Gaps.xl,
                const DemoToolsCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Gaps.xl,
        CircleAvatar(
          radius: 40,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(Icons.home_work_outlined, size: AppSizes.iconXl, color: theme.colorScheme.onPrimaryContainer),
        ),
        Gaps.lg,
        Text(name == null ? 'Add your home' : 'Hi $name, add your home', style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center),
        Gaps.sm,
        Text(
          'Find your society and flat, tell us whether you are the owner or a tenant, and your society office '
          'will approve you.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
