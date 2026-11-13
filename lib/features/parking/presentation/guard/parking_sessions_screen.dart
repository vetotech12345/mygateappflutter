import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';
import 'guard_parking_gate.dart';

/// Guard list of parking sessions. With [exitMode] it is the vehicle exit
/// screen: vehicles inside, searchable, one tap to the exit workflow.
class ParkingSessionsScreen extends StatelessWidget {
  const ParkingSessionsScreen({super.key, this.initialScope = SessionScope.active, this.paidOnly = false, this.exitMode = false});

  final SessionScope initialScope;
  final bool paidOnly;
  final bool exitMode;

  @override
  Widget build(BuildContext context) {
    final title = exitMode ? 'Vehicle exit' : 'Parking sessions';
    return GuardParkingGate(
      title: title,
      child: _SessionsBody(title: title, initialScope: initialScope, paidOnly: paidOnly, exitMode: exitMode),
    );
  }
}

class _SessionsBody extends ConsumerStatefulWidget {
  const _SessionsBody({required this.title, required this.initialScope, required this.paidOnly, required this.exitMode});

  final String title;
  final SessionScope initialScope;
  final bool paidOnly;
  final bool exitMode;

  @override
  ConsumerState<_SessionsBody> createState() => _SessionsBodyState();
}

class _SessionsBodyState extends ConsumerState<_SessionsBody> {
  late SessionScope _scope = widget.exitMode ? SessionScope.active : widget.initialScope;
  late bool _paidOnly = widget.paidOnly;
  VehicleCategory? _category;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final ParkingSessionFilter filter = (
      scope: _scope,
      vehicleId: null,
      category: _category,
      search: _search,
      paidOnly: _paidOnly,
      from: null,
      to: null,
    );
    final value = ref.watch(parkingSessionsProvider(filter));
    final notifier = ref.read(parkingSessionsProvider(filter).notifier);
    final count = value.value?.items.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exitMode && count != null ? '${widget.title} · $count inside' : widget.title),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                AppSearchField(
                  hint: 'Search number, flat, slot or visitor',
                  onChanged: (value) => setState(() => _search = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (!widget.exitMode)
                  ChoiceChipBar<SessionScope>(
                    options: const [
                      ChipOption(value: SessionScope.active, label: 'Inside now', icon: Icons.local_parking_rounded),
                      ChipOption(value: SessionScope.overstay, label: 'Overstay', icon: Icons.timer_off_rounded),
                      ChipOption(value: SessionScope.history, label: 'All', icon: Icons.history_rounded),
                    ],
                    selected: _scope,
                    onSelected: (value) => setState(() => _scope = value),
                  ),
                const SizedBox(height: AppSpacing.sm),
                ChoiceChipBar<VehicleCategory?>(
                  options: [
                    const ChipOption(value: null, label: 'All types'),
                    for (final c in VehicleCategory.values) ChipOption(value: c, label: c.label, icon: c.icon),
                  ],
                  selected: _category,
                  onSelected: (value) => setState(() {
                    _category = value;
                    if (value != null) _paidOnly = false;
                  }),
                ),
                if (_paidOnly)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: const Text('Chargeable only'),
                      onDeleted: () => setState(() => _paidOnly = false),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<ParkingSession>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              empty: EmptyState(
                icon: Icons.local_parking_rounded,
                title: _search.isEmpty ? 'No vehicles here' : 'No matching vehicles',
                message: widget.exitMode
                    ? 'Vehicles appear here after their entry is recorded.'
                    : 'Try another filter.',
                tone: StatusTone.success,
              ),
              itemBuilder: (context, session) => ParkingSessionCard(
                session: session,
                onTap: () => context.push(AppRoutes.guardParkingSession(session.id)),
                trailing: session.isInside
                    ? AppButton.tonal(
                        key: ValueKey('exit-${session.id}'),
                        label: session.exitAllowed ? 'Record exit' : 'Collect charges · exit',
                        icon: Icons.logout_rounded,
                        onPressed: () => context.push(AppRoutes.guardParkingSession(session.id)),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
