import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import 'parking_ui.dart';
import 'parking_widgets.dart';

/// Payment status and the server-issued digital receipt.
class PaymentReceiptScreen extends ConsumerWidget {
  const PaymentReceiptScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(parkingPaymentProvider(paymentId));
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: AsyncValueView<ParkingPayment>(
        value: value,
        onRetry: () => ref.invalidate(parkingPaymentProvider(paymentId)),
        data: (payment) => ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              const ParkingDemoBanner(),
              if (payment.receipt == null)
                InlineBanner(
                  title: payment.status.label,
                  message: payment.status == ParkingPaymentStatus.pending
                      ? 'A receipt is issued once the payment is recorded by the security desk or society office.'
                      : 'No receipt was issued for this payment.',
                  tone: payment.status.tone,
                  icon: Icons.receipt_long_outlined,
                )
              else
                _ReceiptCard(payment: payment, receipt: payment.receipt!),
              Gaps.lg,
              InfoGroup(children: [
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Payment status',
                  value: payment.status.label,
                  trailing: StatusChip(label: payment.status.label, tone: payment.status.tone, dense: true),
                ),
                InfoRow(icon: Icons.currency_rupee_rounded, label: 'Amount', value: payment.amount.format()),
                if (payment.method != null) InfoRow(icon: payment.method!.icon, label: 'Payment method', value: payment.method!.label),
                if (payment.paidAt != null)
                  InfoRow(icon: Icons.event_available_rounded, label: 'Payment date', value: Formatters.smartDateTime(payment.paidAt!)),
                if (payment.vehicleNumber != null)
                  InfoRow(
                    icon: Icons.directions_car_filled_rounded,
                    label: 'Vehicle',
                    value: VehicleNumber.display(payment.vehicleNumber),
                  ),
                if (payment.recordedBy != null) InfoRow(icon: Icons.badge_outlined, label: 'Recorded by', value: payment.recordedBy!),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.payment, required this.receipt});

  final ParkingPayment payment;
  final ParkingReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget amountRow(String label, Money amount, {bool total = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs + 1),
          child: Row(
            children: [
              Expanded(child: Text(label, style: total ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)),
              Text(amount.format(), style: total ? theme.textTheme.titleLarge : theme.textTheme.bodyMedium),
            ],
          ),
        );

    return Card(
      key: const ValueKey('receipt-card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ToneIcon(icon: Icons.receipt_long_rounded, tone: StatusTone.success),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(receipt.societyName ?? 'Parking receipt', style: theme.textTheme.titleMedium),
                      Text('Parking receipt', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.xxl),
            Text('Receipt number', style: theme.textTheme.bodySmall),
            SelectableText(receipt.receiptNumber, style: theme.textTheme.titleLarge?.copyWith(letterSpacing: 1)),
            Gaps.sm,
            Text('Issued ${Formatters.smartDateTime(receipt.issuedAt)}${receipt.issuedBy == null ? '' : ' by ${receipt.issuedBy}'}',
                style: theme.textTheme.bodySmall),
            if (receipt.payerName != null) Text('Received from ${receipt.payerName}', style: theme.textTheme.bodySmall),
            if (payment.description != null) ...[
              Gaps.sm,
              Text(payment.description!, style: theme.textTheme.bodyMedium),
            ],
            const Divider(height: AppSpacing.xxl),
            for (final line in receipt.lines) amountRow(line.label, line.amount),
            if (receipt.subtotal != null) amountRow('Subtotal', receipt.subtotal!),
            if (receipt.tax != null && !receipt.tax!.isZero) amountRow(receipt.taxLabel ?? 'Tax', receipt.tax!),
            const Divider(height: AppSpacing.lg),
            amountRow('Total paid', receipt.total, total: true),
            Gaps.md,
            Text(
              'Issued by the society server. Keep this receipt for your records.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
