import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../application/notice_providers.dart';
import '../../domain/notice.dart';
import '../widgets/notice_card.dart';

const _unreadFilter = '__unread__';

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(referenceDataOrDefaultsProvider).noticeCategories;
    final args = (category: _filter == _unreadFilter ? null : _filter, unreadOnly: _filter == _unreadFilter);
    final value = ref.watch(noticeListProvider(args));
    final notifier = ref.read(noticeListProvider(args).notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Society notices')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<String?>(
              padding: AppSpacing.screenHorizontal,
              options: [
                const ChipOption(value: null, label: 'All'),
                const ChipOption(value: _unreadFilter, label: 'Unread'),
                for (final c in categories) ChipOption(value: c.code, label: c.label),
              ],
              selected: _filter,
              onSelected: (value) => setState(() => _filter = value),
            ),
          ),
          Expanded(
            child: PagedListView<Notice>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              empty: EmptyState(
                icon: Icons.campaign_outlined,
                title: _filter == _unreadFilter ? "You've read every notice" : 'No notices yet',
                message: 'Announcements from your society office appear here.',
              ),
              itemBuilder: (context, notice) => NoticeCard(
                notice: notice,
                onTap: () async {
                  await context.push(AppRoutes.residentNotice(notice.id));
                  notifier.markReadLocally(notice.id);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
