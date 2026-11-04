import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../mock/mock_backend.dart';
import '../../../../mock/mock_seed.dart';

/// DEVELOPMENT ONLY. Lists the mock accounts; hidden in real-API builds.
class DemoAccountsCard extends ConsumerWidget {
  const DemoAccountsCard({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockData) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      accentTone: StatusTone.highlight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(child: Text('Demo accounts', style: theme.textTheme.titleSmall)),
                const StatusChip(label: 'Development only', tone: StatusTone.highlight, dense: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
            child: Text(
              'Mock data mode. Every demo account uses OTP ${MockBackend.demoOtp}.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          for (final account in demoAccounts)
            ListTile(
              key: ValueKey('demo-${account.mobile}'),
              dense: true,
              title: Text(account.label),
              subtitle: Text('${Formatters.mobile(account.mobile)} · ${account.description}'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onSelected(account.mobile),
            ),
        ],
      ),
    );
  }
}
