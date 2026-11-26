import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/directory_providers.dart';
import '../../domain/directory.dart';

/// Society numbers (security, emergency, office, committee) and the residents
/// directory. Residents' numbers appear only when they choose to share them.
class DirectoryScreen extends StatelessWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Directory'),
          bottom: const TabBar(tabs: [Tab(text: 'Important numbers'), Tab(text: 'Residents')]),
        ),
        body: const TabBarView(children: [_ContactsTab(), _ResidentsTab()]),
      ),
    );
  }
}

class _ContactsTab extends ConsumerWidget {
  const _ContactsTab();

  static IconData _icon(ContactCategory category) => switch (category) {
        ContactCategory.security => Icons.shield_outlined,
        ContactCategory.emergency => Icons.emergency_outlined,
        ContactCategory.office => Icons.apartment_rounded,
        ContactCategory.committee => Icons.groups_outlined,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<SocietyContact>>(
      value: ref.watch(societyContactsProvider),
      onRetry: () => ref.invalidate(societyContactsProvider),
      data: (contacts) => ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            for (final category in ContactCategory.values)
              if (contacts.any((c) => c.category == category)) ...[
                SectionHeader(title: category.label),
                Card(
                  child: Column(
                    children: [
                      for (final (i, contact) in contacts.where((c) => c.category == category).indexed) ...[
                        if (i > 0) const Divider(height: AppSpacing.xs),
                        ListTile(
                          leading: ToneIcon(
                            icon: _icon(category),
                            tone: category == ContactCategory.emergency ? StatusTone.danger : StatusTone.primary,
                            size: AppSizes.avatarSm + 4,
                          ),
                          title: Text(contact.name),
                          subtitle: Text('${contact.role} · ${contact.phone}'),
                          trailing: IconButton(
                            key: ValueKey('call-${contact.id}'),
                            tooltip: 'Call ${contact.name}',
                            icon: const Icon(Icons.call_outlined),
                            onPressed: () => callNumber(context, contact.phone.replaceAll(' ', '')),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Gaps.xl,
              ],
          ],
        ),
      ),
    );
  }
}

class _ResidentsTab extends ConsumerStatefulWidget {
  const _ResidentsTab();

  @override
  ConsumerState<_ResidentsTab> createState() => _ResidentsTabState();
}

class _ResidentsTabState extends ConsumerState<_ResidentsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider)?.id;
    final value = ref.watch(directoryResidentsProvider(_query));
    final notifier = ref.read(directoryResidentsProvider(_query).notifier);
    final showMine = ref.watch(showMyNumberProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: SwitchListTile(
                  key: const ValueKey('directory-show-number'),
                  title: const Text('Show my number to neighbours'),
                  subtitle: const Text('Off by default. Your name and flat are always listed.'),
                  value: showMine.value ?? false,
                  onChanged: showMine.isLoading && !showMine.hasValue
                      ? null
                      : (show) async {
                          try {
                            await ref.read(showMyNumberProvider.notifier).set(show);
                          } catch (error) {
                            if (context.mounted) context.showError(error);
                          }
                        },
                ),
              ),
              Gaps.md,
              AppSearchField(
                hint: 'Search name or flat',
                onChanged: (query) => setState(() => _query = query),
              ),
            ],
          ),
        ),
        Expanded(
          child: PagedListView<DirectoryEntry>(
            value: value,
            onLoadMore: notifier.loadMore,
            onRefresh: notifier.refresh,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
            separator: const SizedBox(height: AppSpacing.sm),
            empty: EmptyState(
              compact: true,
              icon: Icons.person_search_outlined,
              title: _query.trim().isEmpty ? 'No residents listed' : 'Nobody matches "${_query.trim()}"',
              message: 'Try a name or a flat number like A-1204.',
            ),
            itemBuilder: (context, entry) => _EntryTile(entry: entry, isYou: entry.userId != null && entry.userId == me),
          ),
        ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.isYou});

  final DirectoryEntry entry;
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mobile = entry.mobile;
    return Card(
      key: ValueKey('directory-${entry.flat.id}-${entry.name}'),
      child: ListTile(
        leading: AppAvatar(name: entry.name, size: AppSizes.avatarSm + 4, tone: StatusTone.info),
        title: Row(
          children: [
            Flexible(child: Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
            if (isYou) ...[Gaps.hSm, const StatusChip(label: 'You', tone: StatusTone.primary, dense: true)],
          ],
        ),
        subtitle: Text(
          '${entry.flat.towerLabel}, Flat ${entry.flat.number}${mobile == null ? '' : ' · ${Formatters.mobile(mobile)}'}',
          style: theme.textTheme.bodySmall,
        ),
        trailing: mobile == null || isYou
            ? null
            : IconButton(
                tooltip: 'Call ${entry.name}',
                icon: const Icon(Icons.call_outlined),
                onPressed: () => callNumber(context, mobile),
              ),
      ),
    );
  }
}
