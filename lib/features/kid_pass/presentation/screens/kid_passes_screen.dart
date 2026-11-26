import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/kid_pass_providers.dart';
import '../../domain/kid_exit_pass.dart';
import '../kid_pass_ui.dart';

/// The flat's kid exit passes: current (valid or in use) and past.
class KidPassesScreen extends ConsumerStatefulWidget {
  const KidPassesScreen({super.key});

  @override
  ConsumerState<KidPassesScreen> createState() => _KidPassesScreenState();
}

class _KidPassesScreenState extends ConsumerState<KidPassesScreen> {
  KidPassScope _scope = KidPassScope.current;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(kidPassListProvider(_scope));
    final notifier = ref.read(kidPassListProvider(_scope).notifier);
    final now = DateTime.now();
    void create() => context.push(AppRoutes.residentNewKidPass);

    return Scaffold(
      appBar: AppBar(title: const Text('Kid Exit Pass')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-kid-pass'),
        heroTag: 'new-kid-pass',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New pass'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: InlineBanner(
              tone: StatusTone.info,
              icon: Icons.child_care_outlined,
              message: 'Security lets your child leave only with a valid pass. '
                  'You are notified when they leave and when they are back.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: ChoiceChipBar<KidPassScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: KidPassScope.current, label: 'Current'),
                ChipOption(value: KidPassScope.past, label: 'Past'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<KidExitPass>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.child_care_outlined,
                title: _scope == KidPassScope.current ? 'No active passes' : 'No past passes',
                message: _scope == KidPassScope.current
                    ? 'Create a pass when your child needs to go out, alone or with someone.'
                    : 'Used, cancelled and expired passes appear here.',
                actionLabel: _scope == KidPassScope.current ? 'Create a pass' : null,
                onAction: _scope == KidPassScope.current ? create : null,
              ),
              itemBuilder: (context, pass) => KidPassCard(
                pass: pass,
                now: now,
                onTap: () => context.push(AppRoutes.residentKidPass(pass.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
