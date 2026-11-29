import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../../domain/visitor_repository.dart';
import '../widgets/visitor_card.dart';
import '../widgets/visitor_decision_buttons.dart';

/// Guard: visitors currently inside, with search and one-tap exit.
class VisitorExitScreen extends ConsumerStatefulWidget {
  const VisitorExitScreen({super.key});

  @override
  ConsumerState<VisitorExitScreen> createState() => _VisitorExitScreenState();
}

class _VisitorExitScreenState extends ConsumerState<VisitorExitScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final args = (scope: VisitorScope.inside, search: _search, status: null, from: null);
    final value = ref.watch(visitorListProvider(args));
    final notifier = ref.read(visitorListProvider(args).notifier);
    final count = value.value?.items.length;

    return Scaffold(
      appBar: AppBar(title: Text(count == null ? context.l10n.visitorExitTitle : context.l10n.visitorExitTitleCount(count))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: AppSearchField(
              hint: context.l10n.searchVisitorsHint,
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          Expanded(
            child: PagedListView<Visitor>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              empty: EmptyState(
                icon: Icons.meeting_room_outlined,
                title: _search.isEmpty ? context.l10n.noVisitorsInside : context.l10n.noMatchingVisitorsInside,
                message: _search.isEmpty ? context.l10n.visitorsInsideEmptyMessage : context.l10n.tryAnotherSearch,
                tone: StatusTone.success,
              ),
              itemBuilder: (context, visitor) => VisitorCard(
                visitor: visitor,
                onTap: () => context.push(AppRoutes.guardVisitor(visitor.id)),
                actions: RecordExitButton(visitor: visitor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
