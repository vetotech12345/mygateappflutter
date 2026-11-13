import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';

/// Rates, server fee estimates, dues, alerts and payment history.
class PaidParkingScreen extends ConsumerWidget {
  const PaidParkingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rates = ref.watch(parkingRatesProvider(null));
    final summary = ref.watch(parkingSummaryProvider).value;
    final config = ref.watch(parkingConfigProvider).value;
    final alerts = (summary?.alerts ?? const <ParkingAlert>[])
        .where((a) =>
            a.type == ParkingAlertType.overstay ||
            a.type == ParkingAlertType.paymentDue ||
            a.type == ParkingAlertType.permitExpiring)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Paid parking')),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(parkingRatesProvider(null));
          ref.invalidate(parkingPaymentsProvider);
          return ref.refresh(parkingSummaryProvider.future);
        },
        child: ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              const ParkingDemoBanner(),
              InlineBanner(
                key: const ValueKey('online-payment-unavailable'),
                title: 'Pay at the gate or society office',
                message: config?.onlinePaymentEnabled ?? false
                    ? "Online payment isn't supported in this version of the app. Charges are collected at the "
                        'security desk or the society office, and receipts appear below.'
                    : 'Online payment is not enabled for your society. Charges are collected at the security desk '
                        'or the society office, and receipts appear below.',
                tone: StatusTone.info,
                icon: Icons.storefront_rounded,
              ),
              Gaps.lg,
              if (summary != null && summary.unpaidAmount.isPositive) ...[
                AppCard(
                  accentTone: StatusTone.warning,
                  child: Row(
                    children: [
                      const ToneIcon(icon: Icons.payments_rounded, tone: StatusTone.warning),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Outstanding parking charges', style: Theme.of(context).textTheme.titleSmall),
                            Text('As calculated by the server', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Text(summary.unpaidAmount.format(), style: Theme.of(context).textTheme.titleLarge),
                    ],
                  ),
                ),
                Gaps.lg,
              ],
              for (final alert in alerts) ...[
                ParkingAlertCard(
                  alert: alert,
                  onTap: alert.type == ParkingAlertType.overstay && alert.referenceId != null
                      ? () => context.push(AppRoutes.residentParkingSession(alert.referenceId!))
                      : null,
                ),
                Gaps.sm,
              ],
              if (alerts.isNotEmpty) Gaps.md,
              const SectionHeader(title: 'Parking rates', subtitle: 'Set by your society'),
              AsyncValueView<List<ParkingRate>>(
                value: rates,
                onRetry: () => ref.invalidate(parkingRatesProvider(null)),
                loading: const LoadingView(),
                data: (items) => items.isEmpty
                    ? const EmptyState(
                        icon: Icons.money_off_rounded,
                        title: 'No paid parking',
                        message: 'Your society has not configured any parking rates.',
                        compact: true,
                      )
                    : Column(
                        children: [
                          for (final rate in items) ...[
                            _RateCard(rate: rate),
                            Gaps.sm,
                          ],
                          Gaps.lg,
                          _EstimateCalculator(rates: items.where((r) => r.billingUnit != BillingUnit.monthly).toList()),
                        ],
                      ),
              ),
              Gaps.xl,
              const SectionHeader(title: 'Payment history'),
              const _PaymentHistory(),
              Gaps.xl,
            ],
          ),
        ),
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({required this.rate});

  final ParkingRate rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      if (rate.freeMinutes > 0) 'first ${Formatters.duration(Duration(minutes: rate.freeMinutes))} free',
      if (rate.maxPerDay != null) 'max ${rate.maxPerDay!.format()} per day',
      if (rate.gracePeriodMinutes > 0) '${rate.gracePeriodMinutes} min grace',
    ].join(' · ');
    return AppCard(
      key: ValueKey('rate-${rate.id}'),
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          ToneIcon(icon: rate.vehicleType?.icon ?? Icons.local_parking_rounded, tone: StatusTone.highlight, size: AppSizes.avatarSm),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rate.name, style: theme.textTheme.titleSmall),
                if (details.isNotEmpty) Text(details, style: theme.textTheme.bodySmall),
                if (rate.description != null) Text(rate.description!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(rate.amount.format(), style: theme.textTheme.titleMedium),
              Text(rate.billingUnit.label, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks the server for an estimate. Nothing is calculated on the device.
class _EstimateCalculator extends ConsumerStatefulWidget {
  const _EstimateCalculator({required this.rates});

  final List<ParkingRate> rates;

  @override
  ConsumerState<_EstimateCalculator> createState() => _EstimateCalculatorState();
}

class _EstimateCalculatorState extends ConsumerState<_EstimateCalculator> {
  static const _durations = [1, 3, 6, 12, 24, 72];

  String? _rateId;
  VehicleType _vehicleType = VehicleType.car;
  DateTime _start = DateTime.now();
  int _hours = 3;
  ParkingQuote? _quote;
  bool _loading = false;

  ParkingRate? get _rate => widget.rates.where((r) => r.id == _rateId).firstOrNull;

  Future<void> _calculate() async {
    final rate = _rate;
    if (rate == null) {
      context.showMessage('Choose a rate first.');
      return;
    }
    setState(() => _loading = true);
    try {
      final quote = await ref.read(parkingActionsProvider).quote(QuoteRequest.estimate(
            rateId: rate.id,
            vehicleType: rate.vehicleType ?? _vehicleType,
            from: _start,
            until: _start.add(Duration(hours: _hours)),
          ));
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: Formatters.startOfDay(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start));
    if (time == null) return;
    setState(() {
      _start = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _quote = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rates.isEmpty) return const SizedBox.shrink();
    final rate = _rate;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Fee estimate', style: Theme.of(context).textTheme.titleMedium),
          Text('The society server calculates the estimate.', style: Theme.of(context).textTheme.bodySmall),
          Gaps.md,
          const FieldLabel('Rate'),
          ChoiceChipBar<String>(
            wrap: true,
            options: [for (final r in widget.rates) ChipOption(value: r.id, label: r.name)],
            selected: _rateId,
            onSelected: (value) => setState(() {
              _rateId = value;
              _quote = null;
            }),
          ),
          if (rate != null && rate.vehicleType == null) ...[
            Gaps.md,
            const FieldLabel('Vehicle type'),
            VehicleTypeSelector(value: _vehicleType, onChanged: (t) => setState(() => _vehicleType = t)),
          ],
          Gaps.md,
          PickerTile(label: 'From', value: Formatters.smartDateTime(_start), icon: Icons.schedule_rounded, onTap: _pickStart),
          Gaps.md,
          const FieldLabel('Duration'),
          ChoiceChipBar<int>(
            wrap: true,
            options: [for (final h in _durations) ChipOption(value: h, label: h < 24 ? '$h h' : '${h ~/ 24} d')],
            selected: _hours,
            onSelected: (value) => setState(() {
              _hours = value;
              _quote = null;
            }),
          ),
          Gaps.lg,
          AppButton.tonal(
            key: const ValueKey('calculate-estimate'),
            label: 'Get estimate',
            icon: Icons.calculate_rounded,
            isLoading: _loading,
            onPressed: _calculate,
          ),
          if (_quote != null) ...[
            Gaps.lg,
            QuoteCard(quote: _quote!),
          ],
        ],
      ),
    );
  }
}

class _PaymentHistory extends ConsumerWidget {
  const _PaymentHistory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(parkingPaymentsProvider);
    return value.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(parkingPaymentsProvider)),
      data: (state) {
        if (state.items.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No payments yet',
            message: 'Receipts for parking charges paid at the gate or office appear here.',
            compact: true,
          );
        }
        return Column(
          children: [
            for (final payment in state.items) ...[
              PaymentTile(payment: payment, onTap: () => context.push(AppRoutes.residentParkingPayment(payment.id))),
              Gaps.sm,
            ],
            if (state.hasMore)
              AppButton.text(
                label: 'Load more',
                isLoading: state.isLoadingMore,
                onPressed: () => ref.read(parkingPaymentsProvider.notifier).loadMore(),
              ),
          ],
        );
      },
    );
  }
}

class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.payment, this.onTap});

  final ParkingPayment payment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = payment;
    final when = p.paidAt ?? p.createdAt;
    return AppCard(
      key: ValueKey('payment-${p.id}'),
      onTap: onTap,
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          ToneIcon(icon: p.method?.icon ?? Icons.receipt_long_rounded, tone: p.status.tone, size: AppSizes.avatarSm),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.description ?? 'Parking charge', style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(
                  [
                    Formatters.smartDateTime(when),
                    if (p.method != null) p.method!.label,
                    if (p.receipt != null) p.receipt!.receiptNumber,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusChip(label: p.status.label, tone: p.status.tone, dense: true),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(p.amount.format(), style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
