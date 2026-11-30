import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/kid_pass_providers.dart';
import '../../domain/kid_exit_pass.dart';
import '../kid_pass_ui.dart';

/// Resident dashboard: children of the flat who are outside right now.
/// Renders nothing otherwise. Polls while a pass is valid or in use, so the
/// exit and return show up even without push notifications.
class KidsOutBanner extends ConsumerStatefulWidget {
  const KidsOutBanner({super.key});

  @override
  ConsumerState<KidsOutBanner> createState() => _KidsOutBannerState();
}

class _KidsOutBannerState extends ConsumerState<KidsOutBanner> {
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval * 2, (_) {
      if (!mounted) return;
      final passes = ref.read(currentKidPassesProvider).value ?? const <KidExitPass>[];
      if (passes.isNotEmpty) ref.invalidate(currentKidPassesProvider);
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final out = (ref.watch(currentKidPassesProvider).value ?? const <KidExitPass>[])
        .where((p) => p.status == KidPassStatus.exited)
        .toList();
    if (out.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final pass in out) ...[
            AppCard(
              key: ValueKey('kid-out-${pass.id}'),
              accentTone: pass.isOverdueAt(now) ? StatusTone.danger : StatusTone.warning,
              onTap: () => context.push(AppRoutes.residentKidPass(pass.id)),
              child: Row(
                children: [
                  Icon(
                    pass.phaseAt(now).icon,
                    color: (pass.isOverdueAt(now) ? StatusTone.danger : StatusTone.warning).resolve(context).solid,
                  ),
                  Gaps.hMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pass.isOverdueAt(now) ? CurrentStrings.value.kidNotBackYet(pass.firstName) : CurrentStrings.value.kidIsOut(pass.firstName),
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          CurrentStrings.value.kidLeftBackBy(Formatters.time(pass.exitAt ?? pass.validFrom), Formatters.time(pass.validUntil)),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            if (pass != out.last) Gaps.sm,
          ],
        ],
      ),
    );
  }
}
