import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/bill_providers.dart';
import '../../domain/maintenance_bill.dart';
import '../bill_ui.dart';

/// The flat's maintenance bills: what is due, and the payment history.
class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  BillScope _scope = BillScope.due;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(billListProvider(_scope));
    final notifier = ref.read(billListProvider(_scope).notifier);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Maintenance bills')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: _SummaryCard(),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: ChoiceChipBar<BillScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: BillScope.due, label: 'To pay'),
                ChipOption(value: BillScope.paid, label: 'Paid'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<MaintenanceBill>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: () async {
                ref.invalidate(billSummaryProvider);
                await notifier.refresh();
              },
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
              empty: EmptyState(
                icon: _scope == BillScope.due ? Icons.task_alt_rounded : Icons.receipt_long_outlined,
                title: _scope == BillScope.due ? 'Nothing to pay' : 'No paid bills yet',
                message: _scope == BillScope.due
                    ? 'All your maintenance bills are settled.'
                    : 'Bills the society office marks as paid show here.',
              ),
              itemBuilder: (context, bill) => BillCard(
                bill: bill,
                now: now,
                onTap: () => context.push(AppRoutes.residentBill(bill.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(billSummaryProvider).value;
    if (summary == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final tone = summary.allClear ? StatusTone.success : (summary.overdueCount > 0 ? StatusTone.danger : StatusTone.warning);
    return AppCard(
      key: const ValueKey('bill-summary'),
      accentTone: tone,
      child: Row(
        children: [
          ToneIcon(icon: summary.allClear ? Icons.task_alt_rounded : Icons.account_balance_wallet_outlined, tone: tone),
          Gaps.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary.allClear ? 'All paid up' : 'Outstanding', style: theme.textTheme.bodySmall),
                Text(summary.outstanding.format(), style: theme.textTheme.headlineSmall),
                if (summary.overdueCount > 0)
                  Text('${Formatters.plural(summary.overdueCount, 'bill')} overdue', style: theme.textTheme.bodySmall)
                else if (summary.nextDueDate != null)
                  Text('Next due ${Formatters.date(summary.nextDueDate!)}', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
