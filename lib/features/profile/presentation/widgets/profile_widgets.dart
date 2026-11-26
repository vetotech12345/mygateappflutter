import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/theme_mode_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.user, this.badge});

  final AppUser user;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            AppAvatar(name: user.displayName, imageUrl: user.avatarUrl, size: AppSizes.avatarLg),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.displayName, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(Formatters.mobile(user.mobile), style: theme.textTheme.bodyMedium),
                  if (user.email != null) Text(user.email!, style: theme.textTheme.bodySmall),
                  if (badge != null) ...[const SizedBox(height: AppSpacing.sm), badge!],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit profile',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoutes.editProfile),
            ),
          ],
        ),
      ),
    );
  }
}

/// Theme mode, notification preferences and app info.
class SettingsSection extends ConsumerWidget {
  const SettingsSection({super.key, this.helpRoute});

  /// Help & Support screen for this role, or `null` to hide the entry.
  final String? helpRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final help = helpRoute;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Settings'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Notification preferences'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.notificationSettings),
              ),
              const Divider(),
              if (help != null) ...[
                ListTile(
                  key: const ValueKey('profile-help'),
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(help),
                ),
                const Divider(),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.lg),
                        Text('Theme', style: Theme.of(context).textTheme.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ChoiceChipBar<ThemeMode>(
                      wrap: true,
                      options: const [
                        ChipOption(value: ThemeMode.system, label: 'System', icon: Icons.brightness_auto_outlined),
                        ChipOption(value: ThemeMode.light, label: 'Light', icon: Icons.light_mode_outlined),
                        ChipOption(value: ThemeMode.dark, label: 'Dark', icon: Icons.dark_mode_outlined),
                      ],
                      selected: mode,
                      onSelected: (value) => ref.read(themeModeProvider.notifier).setMode(value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LogoutButton extends ConsumerStatefulWidget {
  const LogoutButton({super.key});

  @override
  ConsumerState<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends ConsumerState<LogoutButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton.outlined(
          key: const ValueKey('logout'),
          label: 'Log out',
          icon: Icons.logout_rounded,
          isLoading: _busy,
          onPressed: () async {
            final confirmed = await showConfirmDialog(
              context,
              title: 'Log out?',
              message: 'You will stop receiving gate notifications on this device until you sign in again.',
              confirmLabel: 'Log out',
              destructive: true,
            );
            if (!confirmed) return;
            setState(() => _busy = true);
            await ref.read(authControllerProvider.notifier).logout();
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '${AppConstants.appName} v${AppConstants.appVersion}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => StatusChip(label: label, tone: StatusTone.primary, icon: icon, dense: true);
}
