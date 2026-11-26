import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/gate_pass_providers.dart';
import '../../domain/gate_pass.dart';
import '../gate_pass_ui.dart';

/// The flat's gate passes: unused ones and past ones.
class GatePassesScreen extends ConsumerStatefulWidget {
  const GatePassesScreen({super.key});

  @override
  ConsumerState<GatePassesScreen> createState() => _GatePassesScreenState();
}

class _GatePassesScreenState extends ConsumerState<GatePassesScreen> {
  GatePassScope _scope = GatePassScope.current;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(gatePassListProvider(_scope));
    final notifier = ref.read(gatePassListProvider(_scope).notifier);
    final now = DateTime.now();
    void create() => context.push(AppRoutes.residentNewGatePass);

    return Scaffold(
      appBar: AppBar(title: const Text('Gate Pass')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-gate-pass'),
        heroTag: 'new-gate-pass',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New gate pass'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<GatePassScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: GatePassScope.current, label: 'Active'),
                ChipOption(value: GatePassScope.past, label: 'Past'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<GatePass>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.inventory_2_outlined,
                title: _scope == GatePassScope.current ? 'No active gate passes' : 'No past gate passes',
                message: _scope == GatePassScope.current
                    ? 'Moving out, sending something for repair or selling furniture? Create a pass so security lets the items out.'
                    : 'Passes that were used, stopped, cancelled or expired appear here.',
                actionLabel: _scope == GatePassScope.current ? 'Create a gate pass' : null,
                onAction: _scope == GatePassScope.current ? create : null,
              ),
              itemBuilder: (context, pass) => GatePassCard(
                pass: pass,
                now: now,
                onTap: () => context.push(AppRoutes.residentGatePass(pass.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
