import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../visitors/domain/visitor.dart';
import '../../../visitors/domain/visitor_repository.dart';
import '../../../visitors/presentation/widgets/visitor_card.dart';
import '../../application/service_visit_providers.dart';

/// Plumbers, electricians and other one-time service visits of the flat.
/// Each one is a pre-approved visitor, so the detail screen shows its code.
class ServiceVisitsScreen extends ConsumerStatefulWidget {
  const ServiceVisitsScreen({super.key});

  @override
  ConsumerState<ServiceVisitsScreen> createState() => _ServiceVisitsScreenState();
}

class _ServiceVisitsScreenState extends ConsumerState<ServiceVisitsScreen> {
  VisitorScope _scope = VisitorScope.expected;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(serviceVisitListProvider(_scope));
    final notifier = ref.read(serviceVisitListProvider(_scope).notifier);
    void create() => context.push(AppRoutes.residentNewServiceVisit);

    return Scaffold(
      appBar: AppBar(title: const Text('Service Visit')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-service-visit'),
        heroTag: 'new-service-visit',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Book a visit'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<VisitorScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: VisitorScope.expected, label: 'Expected'),
                ChipOption(value: VisitorScope.inside, label: 'Inside now'),
                ChipOption(value: VisitorScope.history, label: 'All'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<Visitor>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.handyman_outlined,
                title: switch (_scope) {
                  VisitorScope.inside => 'No service person inside',
                  VisitorScope.history => 'No service visits yet',
                  _ => 'No visits expected',
                },
                message: 'Expecting a plumber, electrician or AC technician? Book the visit so security lets them in with a code.',
                actionLabel: _scope == VisitorScope.expected ? 'Book a visit' : null,
                onAction: _scope == VisitorScope.expected ? create : null,
              ),
              itemBuilder: (context, visitor) => VisitorCard(
                visitor: visitor,
                onTap: () => context.push(AppRoutes.residentVisitor(visitor.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
