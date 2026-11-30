import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/maintenance_bill.dart';

final _month = DateFormat('MMMM yyyy');

extension MaintenanceBillUi on MaintenanceBill {
  /// "November 2026"
  String get periodLabel => _month.format(period);

  /// Status as the resident should read it today: overdue beats unpaid.
  (String, StatusTone, IconData) statusAt(DateTime now) {
    if (status == BillStatus.waived) return ('Waived', StatusTone.neutral, Icons.money_off_rounded);
    if (isSettled) return ('Paid', StatusTone.success, Icons.check_circle_outline_rounded);
    if (isOverdueAt(now)) return ('Overdue', StatusTone.danger, Icons.warning_amber_rounded);
    if (status == BillStatus.partiallyPaid || paid.isPositive) return ('Part paid', StatusTone.warning, Icons.timelapse_rounded);
    return ('Due', StatusTone.warning, Icons.schedule_rounded);
  }

  /// "Due in 5 days" / "Due today" / "3 days overdue" / "Paid 18 Nov".
  String dueLabelAt(DateTime now) {
    if (isSettled) {
      final last = payments.isEmpty ? null : payments.map((p) => p.paidAt).reduce((a, b) => a.isAfter(b) ? a : b);
      return last == null ? 'Settled' : 'Paid ${Formatters.shortDate(last)}';
    }
    final days = daysToDue(now);
    if (days > 1) return 'Due in $days days · ${Formatters.shortDate(dueDate)}';
    if (days == 1) return 'Due tomorrow';
    if (days == 0) return 'Due today';
    return '${Formatters.plural(-days, 'day')} overdue';
  }
}

class BillStatusChip extends StatelessWidget {
  const BillStatusChip({super.key, required this.bill, required this.now, this.dense = true});

  final MaintenanceBill bill;
  final DateTime now;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (label, tone, icon) = bill.statusAt(now);
    return StatusChip(label: label, tone: tone, icon: icon, dense: dense);
  }
}

class BillCard extends StatelessWidget {
  const BillCard({super.key, required this.bill, required this.now, this.onTap});

  final MaintenanceBill bill;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settled = bill.isSettled;
    return AppCard(
      key: ValueKey('bill-${bill.id}'),
      onTap: onTap,
      accentTone: bill.isOverdueAt(now) ? StatusTone.danger : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(bill.periodLabel, style: theme.textTheme.titleSmall)),
              Gaps.hSm,
              Flexible(child: BillStatusChip(bill: bill, now: now)),
            ],
          ),
          Gaps.xs,
          Text(
            settled ? bill.total.format() : '${bill.balance.format()} to pay',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text('${bill.flat.label} · ${bill.dueLabelAt(now)}', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
