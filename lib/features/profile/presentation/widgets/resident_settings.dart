import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../home_setup/application/home_setup_providers.dart';
import '../../../home_setup/domain/home_setup.dart';
import '../../../home_setup/presentation/home_setup_widgets.dart';

/// The resident's settings, laid out like the Settings screen residents know:
/// notification test, security alerts, Manage Flats, general settings, and
/// the footer with the legal links and the version.
class ResidentSettings extends ConsumerStatefulWidget {
  const ResidentSettings({super.key});

  @override
  ConsumerState<ResidentSettings> createState() => _ResidentSettingsState();
}

class _ResidentSettingsState extends ConsumerState<ResidentSettings> {
  bool _testing = false;

  Future<void> _testNotification() async {
    setState(() => _testing = true);
    try {
      await ref.read(homeSetupActionsProvider).sendTestNotification();
      if (mounted) {
        context.showMessage(
          "Test notification sent. If it doesn't arrive in a minute, allow notifications for "
          '${AppConstants.appName} in your phone settings.',
        );
      }
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _tellAFriend() async {
    final link = AppConstants.shareUrl.isEmpty ? '' : '\n${AppConstants.shareUrl}';
    await SharePlus.instance.share(ShareParams(
      subject: AppConstants.appName,
      text: 'I use ${AppConstants.appName} for visitor approvals, deliveries and society updates. '
          'Ask your society office to add your society.$link',
    ));
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will stop getting visitor requests and alerts on this phone until you sign in again.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final homes = ref.watch(myHomesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ------------------------------------------- notification test
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: ListTile(
            key: const ValueKey('test-notification'),
            title: Text('Not Getting Notifications ?', style: theme.textTheme.bodyLarge),
            trailing: _testing
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Test Now', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
            onTap: _testing ? null : _testNotification,
          ),
        ),
        Card(
          child: _SettingsTile(
            icon: Icons.sensors_rounded,
            title: 'Security Alert List',
            onTap: () => context.push(AppRoutes.residentAlerts),
          ),
        ),
        Gaps.xl,

        // ----------------------------------------------- manage flats
        SectionHeader(title: 'Manage Flats', actionLabel: 'View all', onAction: () => context.push(AppRoutes.myHomes)),
        Card(
          child: Column(
            children: [
              ...switch (homes) {
                AsyncData(:final value) => [
                    for (final home in value) ...[
                      ListTile(
                        key: ValueKey('manage-flat-${home.id}'),
                        leading: const _CircleIcon(Icons.home_outlined),
                        title: Text(home.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: home.status == HomeRequestStatus.active ? null : HomeStatusChip(home.status),
                        onTap: () => context.push(AppRoutes.myHomes),
                      ),
                      const Divider(height: 1),
                    ],
                  ],
                AsyncError() => [
                    ListTile(
                      title: const Text("Couldn't load your flats"),
                      trailing: TextButton(onPressed: () => ref.invalidate(myHomesProvider), child: const Text('Retry')),
                    ),
                    const Divider(height: 1),
                  ],
                _ => [
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
              },
              ListTile(
                key: const ValueKey('add-flat'),
                leading: const _CircleIcon(Icons.add_rounded, outlined: true),
                title: Text('Add Flat/Villa/Office', style: theme.textTheme.titleSmall),
                onTap: () => context.push(AppRoutes.addHome),
              ),
            ],
          ),
        ),
        Gaps.xl,

        // -------------------------------------------- general settings
        const SectionHeader(title: 'General Settings'),
        Card(
          child: Column(
            children: [
              _SettingsTile(
                icon: Icons.help_outline_rounded,
                title: 'Support & Feedback',
                onTap: () => context.push(AppRoutes.residentHelp),
              ),
              const Divider(height: 1),
              _SettingsTile(
                key: const ValueKey('tell-a-friend'),
                icon: Icons.share_outlined,
                title: 'Tell a friend about ${AppConstants.appName}',
                onTap: _tellAFriend,
              ),
              const Divider(height: 1),
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'Account Information',
                onTap: () => context.push(AppRoutes.editProfile),
              ),
              const Divider(height: 1),
              _SettingsTile(
                key: const ValueKey('logout'),
                icon: Icons.logout_rounded,
                title: 'Logout',
                onTap: _logout,
              ),
            ],
          ),
        ),
        Gaps.xxl,

        // ------------------------------------------------------- footer
        Icon(Icons.shield_outlined, size: AppSizes.iconXl, color: theme.colorScheme.primary),
        Gaps.xs,
        Text(AppConstants.appName, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        if (AppConstants.termsUrl.isNotEmpty || AppConstants.privacyUrl.isNotEmpty) ...[
          Gaps.sm,
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (AppConstants.termsUrl.isNotEmpty)
                const _FooterLink(label: 'Terms & Conditions', url: AppConstants.termsUrl),
              if (AppConstants.termsUrl.isNotEmpty && AppConstants.privacyUrl.isNotEmpty)
                Text('|', style: theme.textTheme.bodyMedium),
              if (AppConstants.privacyUrl.isNotEmpty)
                const _FooterLink(label: 'Privacy Policy', url: AppConstants.privacyUrl),
            ],
          ),
        ],
        Gaps.sm,
        Text(
          'Version ${AppConstants.appVersion}',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({super.key, required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: _CircleIcon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      );
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon(this.icon, {this.outlined = false});

  final IconData icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: AppSizes.avatarMd,
      height: AppSizes.avatarMd,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outlined ? null : scheme.surfaceContainerHighest,
        border: outlined ? Border.all(color: scheme.primary, width: 1.5) : null,
      ),
      child: Icon(icon, color: outlined ? scheme.primary : scheme.onSurfaceVariant),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => openExternalUrl(context, url),
        child: Text(label, style: const TextStyle(decoration: TextDecoration.underline)),
      );
}
