import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/locale_controller.dart';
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
import '../../../../l10n/l10n.dart';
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
              tooltip: context.l10n.editProfile,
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
  const SettingsSection({super.key, this.helpRoute, this.showLanguage = true});

  /// Help & Support screen for this role, or `null` to hide the entry.
  final String? helpRoute;

  /// Language choice; hidden for residents, whose app is English only.
  final bool showLanguage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final language = ref.watch(localeProvider)?.languageCode ?? _phoneLanguage;
    final help = helpRoute;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.settings),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l10n.notificationPreferences),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.notificationSettings),
              ),
              const Divider(),
              if (help != null) ...[
                ListTile(
                  key: const ValueKey('profile-help'),
                  leading: const Icon(Icons.help_outline_rounded),
                  title: Text(l10n.helpSupport),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(help),
                ),
                const Divider(),
              ],
              if (showLanguage) ...[
                _SettingChoices<String>(
                  key: const ValueKey('language-setting'),
                  icon: Icons.translate_rounded,
                  title: l10n.language,
                  options: [
                    ChipOption(value: _phoneLanguage, label: l10n.languagePhone, icon: Icons.phone_android_rounded),
                    ChipOption(value: 'en', label: l10n.languageEnglish),
                    ChipOption(value: 'hi', label: l10n.languageHindi),
                  ],
                  selected: language,
                  onSelected: (code) =>
                      ref.read(localeProvider.notifier).setLocale(code == _phoneLanguage ? null : Locale(code)),
                ),
                const Divider(),
              ],
              _SettingChoices<ThemeMode>(
                icon: Icons.palette_outlined,
                title: l10n.theme,
                options: [
                  ChipOption(value: ThemeMode.system, label: l10n.themeSystem, icon: Icons.brightness_auto_outlined),
                  ChipOption(value: ThemeMode.light, label: l10n.themeLight, icon: Icons.light_mode_outlined),
                  ChipOption(value: ThemeMode.dark, label: l10n.themeDark, icon: Icons.dark_mode_outlined),
                ],
                selected: mode,
                onSelected: (value) => ref.read(themeModeProvider.notifier).setMode(value),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static const _phoneLanguage = 'system';
}

/// A titled row of choice chips inside the settings card.
class _SettingChoices<T> extends StatelessWidget {
  const _SettingChoices({
    super.key,
    required this.icon,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String title;
  final List<ChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ChoiceChipBar<T>(wrap: true, options: options, selected: selected, onSelected: onSelected),
        ],
      ),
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
          label: context.l10n.logOut,
          icon: Icons.logout_rounded,
          isLoading: _busy,
          onPressed: () async {
            final confirmed = await showConfirmDialog(
              context,
              title: context.l10n.logOutQuestion,
              message: context.l10n.logOutMessage,
              confirmLabel: context.l10n.logOut,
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
