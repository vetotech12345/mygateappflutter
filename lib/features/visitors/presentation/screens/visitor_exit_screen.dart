import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      appBar: AppBar(title: Text(count == null ? 'Visitor exit' : 'Visitor exit · $count inside')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: AppSearchField(
              hint: 'Search name, mobile, flat or vehicle',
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
                title: _search.isEmpty ? 'No visitors inside' : 'No matching visitors inside',
                message: _search.isEmpty ? 'Visitors appear here after their entry is recorded.' : 'Try another name, flat or mobile number.',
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
