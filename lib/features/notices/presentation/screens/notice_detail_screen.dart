import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/live_refresh.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../application/notice_providers.dart';
import '../../domain/notice.dart';
import '../widgets/notice_card.dart';

class NoticeDetailScreen extends ConsumerStatefulWidget {
  const NoticeDetailScreen({super.key, required this.noticeId});

  final String noticeId;

  @override
  ConsumerState<NoticeDetailScreen> createState() => _NoticeDetailScreenState();
}

class _NoticeDetailScreenState extends ConsumerState<NoticeDetailScreen> {
  bool _markedRead = false;

  void _markRead(Notice notice) {
    if (_markedRead || notice.isRead) return;
    _markedRead = true;
    ref.read(noticeRepositoryProvider).markRead(notice.id).then((_) {
      if (mounted) ref.read(liveRefreshProvider.notifier).bump();
    }).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(noticeDetailProvider(widget.noticeId));
    final loaded = value.value;
    if (loaded != null && !_markedRead) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _markRead(loaded));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Notice')),
      body: AsyncValueView<Notice>(
        value: value,
        onRetry: () => ref.invalidate(noticeDetailProvider(widget.noticeId)),
        data: (notice) => ContentContainer(child: _NoticeBody(notice: notice)),
      ),
    );
  }
}

class _NoticeBody extends ConsumerWidget {
  const _NoticeBody({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).noticeCategories, notice.categoryCode);
    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (notice.isImportant)
              const StatusChip(label: 'Important', tone: StatusTone.danger, icon: Icons.priority_high_rounded),
            StatusChip(label: category, tone: StatusTone.primary, icon: noticeCategoryIcon(notice.categoryCode)),
            if (notice.audienceLabel != null)
              StatusChip(label: notice.audienceLabel!, tone: StatusTone.neutral, icon: Icons.groups_outlined),
          ],
        ),
        Gaps.lg,
        Text(notice.title, style: theme.textTheme.headlineSmall),
        Gaps.sm,
        Text(
          '${notice.postedBy} · ${Formatters.weekdayDate(notice.publishedAt)}, ${Formatters.time(notice.publishedAt)}',
          style: theme.textTheme.bodySmall,
        ),
        Gaps.xl,
        SelectableText(notice.body, style: theme.textTheme.bodyLarge),
        if (notice.attachments.isNotEmpty) ...[
          Gaps.xxl,
          const SectionHeader(title: 'Attachments'),
          Card(
            child: Column(
              children: [
                for (final attachment in notice.attachments)
                  ListTile(
                    leading: const Icon(Icons.picture_as_pdf_outlined),
                    title: Text(attachment.name),
                    subtitle: attachment.sizeLabel == null ? null : Text(attachment.sizeLabel!),
                    trailing: const Icon(Icons.open_in_new_rounded),
                    onTap: () => openExternalUrl(context, attachment.url),
                  ),
              ],
            ),
          ),
        ],
        Gaps.xl,
      ],
    );
  }
}
