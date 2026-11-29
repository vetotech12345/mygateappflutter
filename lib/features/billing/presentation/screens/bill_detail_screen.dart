import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/bill_providers.dart';
import '../../domain/maintenance_bill.dart';
import '../bill_ui.dart';

/// Bill breakdown, what is left to pay, and every payment recorded.
class BillDetailScreen extends ConsumerWidget {
  const BillDetailScreen({super.key, required this.billId});

  final String billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(billProvider(billId));
    return Scaffold(
      appBar: AppBar(title: const Text('Bill')),
      body: AsyncValueView<MaintenanceBill>(
        value: value,
        onRetry: () => ref.invalidate(billProvider(billId)),
        data: (bill) => RefreshIndicator(
          onRefresh: () => ref.refresh(billProvider(billId).future),
          child: ContentContainer(child: _BillBody(bill: bill, now: DateTime.now())),
        ),
      ),
    );
  }
}

class _BillBody extends StatelessWidget {
  const _BillBody({required this.bill, required this.now});

  final MaintenanceBill bill;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Row(
          children: [
            Expanded(child: Text(bill.periodLabel, style: theme.textTheme.titleLarge)),
            BillStatusChip(bill: bill, now: now, dense: false),
          ],
        ),
        Gaps.xs,
        Text('${bill.billNumber} · ${bill.flat.label}', style: theme.textTheme.bodySmall),
        Gaps.lg,
        if (bill.isOverdueAt(now))
          InlineBanner(
            tone: StatusTone.danger,
            icon: Icons.warning_amber_rounded,
            message: 'This bill was due on ${Formatters.date(bill.dueDate)}. A late fee may be added to next month.',
          )
        else if (!bill.isSettled)
          InlineBanner(
            tone: StatusTone.info,
            icon: Icons.schedule_rounded,
            message: '${bill.dueLabelAt(now)}. Pay at the society office; the office records your payment here.',
          ),
        Gaps.lg,
        const SectionHeader(title: 'Breakdown'),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              children: [
                for (final line in bill.lines) _AmountRow(label: line.label, amount: line.amount.format()),
                const Divider(),
                _AmountRow(label: 'Total', amount: bill.total.format(), strong: true),
                if (bill.paid.isPositive) _AmountRow(label: 'Paid', amount: '− ${bill.paid.format()}'),
                if (!bill.isSettled) _AmountRow(label: 'Left to pay', amount: bill.balance.format(), strong: true),
              ],
            ),
          ),
        ),
        Gaps.lg,
        InfoRow(icon: Icons.event_outlined, label: 'Issued', value: Formatters.date(bill.issuedAt)),
        InfoRow(icon: Icons.event_available_outlined, label: 'Due by', value: Formatters.date(bill.dueDate)),
        if (bill.note != null) InfoRow(icon: Icons.notes_rounded, label: 'Note', value: bill.note!),
        Gaps.lg,
        SectionHeader(title: 'Payments', subtitle: bill.payments.isEmpty ? 'None recorded yet' : null),
        for (final payment in bill.payments)
          Card(
            key: ValueKey('payment-${payment.id}'),
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(payment.amount.format()),
              subtitle: Text(
                [payment.method.label, Formatters.smartDateTime(payment.paidAt), ?payment.reference].join(' · '),
              ),
            ),
          ),
        Gaps.xl,
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount, this.strong = false});

  final String label;
  final String amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = strong ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Gaps.hMd,
          Text(amount, style: style),
        ],
      ),
    );
  }
}
