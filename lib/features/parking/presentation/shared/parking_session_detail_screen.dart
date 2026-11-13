import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import 'parking_ui.dart';
import 'parking_widgets.dart';

/// One parking session. Guards also get the charge, payment and exit
/// workflow here.
class ParkingSessionDetailScreen extends ConsumerWidget {
  const ParkingSessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(parkingSessionProvider(sessionId));
    final user = ref.watch(currentUserProvider);
    final isGuard = user?.role == UserRole.guard;
    return Scaffold(
      appBar: AppBar(title: const Text('Parking session')),
      body: AsyncValueView<ParkingSession>(
        value: value,
        onRetry: () => ref.invalidate(parkingSessionProvider(sessionId)),
        data: (session) => RefreshIndicator(
          onRefresh: () => ref.refresh(parkingSessionProvider(sessionId).future),
          child: ContentContainer(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                const ParkingDemoBanner(),
                _SessionHeader(session: session),
                Gaps.xl,
                const SectionHeader(title: 'Details'),
                _SessionInfo(session: session),
                Gaps.xl,
                const SectionHeader(title: 'Charges'),
                _ChargesInfo(session: session, isGuard: isGuard),
                if (isGuard && session.isInside) ...[
                  Gaps.xl,
                  _GuardExitPanel(session: session, guard: user!.guard!),
                ],
                Gaps.xl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.session});

  final ParkingSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = session;
    return AppCard(
      accentTone: s.status == ParkingSessionStatus.overstay ? StatusTone.danger : null,
      child: Column(
        children: [
          ToneIcon(icon: vehicleTypeIcon(s.vehicleType), tone: s.category.tone, size: AppSizes.avatarLg),
          Gaps.md,
          VehiclePlate(number: s.vehicleNumber, large: true),
          Gaps.sm,
          if (s.vehicle != null && s.vehicle!.description.isNotEmpty)
            Text(s.vehicle!.description, style: theme.textTheme.bodyMedium),
          Gaps.md,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.center,
            children: [
              StatusChip(label: s.category.label, tone: s.category.tone, icon: s.category.icon),
              StatusChip(label: s.status.label, tone: s.status.tone),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionInfo extends StatelessWidget {
  const _SessionInfo({required this.session});

  final ParkingSession session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final now = DateTime.now();
    return InfoGroup(children: [
      if (s.flat != null) InfoRow(icon: Icons.door_front_door_outlined, label: 'Flat', value: s.flat!.label),
      if (s.visitorName != null) InfoRow(icon: Icons.person_outline_rounded, label: 'Visitor', value: s.visitorName!),
      InfoRow(icon: Icons.local_parking_rounded, label: 'Parking slot', value: s.slot?.label ?? 'Not assigned'),
      if (s.permit != null) InfoRow(icon: Icons.confirmation_number_outlined, label: 'Permit', value: s.permit!.permitNumber),
      InfoRow(
        icon: Icons.login_rounded,
        label: 'Entry',
        value: [Formatters.smartDateTime(s.entryAt, now: now), if (s.entryGate != null) s.entryGate!.name].join(' · '),
      ),
      if (s.exitAt != null)
        InfoRow(
          icon: Icons.logout_rounded,
          label: 'Exit',
          value: [Formatters.smartDateTime(s.exitAt!, now: now), if (s.exitGate != null) s.exitGate!.name].join(' · '),
        ),
      InfoRow(
        icon: Icons.timelapse_rounded,
        label: s.isInside ? 'Inside for' : 'Duration',
        value: Formatters.duration(s.durationAt(now)),
      ),
      if (s.validUntil != null)
        InfoRow(icon: Icons.event_busy_rounded, label: 'Authorised until', value: Formatters.smartDateTime(s.validUntil!, now: now)),
      if (s.recordedBy != null) InfoRow(icon: Icons.badge_outlined, label: 'Recorded by', value: s.recordedBy!),
    ]);
  }
}

class _ChargesInfo extends StatelessWidget {
  const _ChargesInfo({required this.session, required this.isGuard});

  final ParkingSession session;
  final bool isGuard;

  @override
  Widget build(BuildContext context) {
    final c = session.charges;
    if (!c.isChargeable) {
      return const InfoGroup(children: [
        InfoRow(icon: Icons.money_off_rounded, label: 'Charges', value: 'No charge for this vehicle'),
      ]);
    }
    final paymentId = c.paymentId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoGroup(children: [
          if (c.rate != null)
            InfoRow(
              icon: Icons.price_change_outlined,
              label: 'Rate',
              value: '${c.rate!.name} · ${c.rate!.amount.format()} ${c.rate!.billingUnit.label}',
            ),
          if (c.estimated != null && session.isInside)
            InfoRow(icon: Icons.calculate_outlined, label: 'Due now (server estimate)', value: c.estimated!.format()),
          if (c.finalAmount != null) InfoRow(icon: Icons.receipt_long_outlined, label: 'Paid so far', value: c.finalAmount!.format()),
          InfoRow(
            icon: Icons.payments_outlined,
            label: 'Payment status',
            value: c.paymentStatus.label,
            trailing: StatusChip(label: c.paymentStatus.label, tone: c.paymentStatus.tone, dense: true),
          ),
        ]),
        if (paymentId != null) ...[
          Gaps.md,
          AppButton.outlined(
            label: 'View receipt',
            icon: Icons.receipt_long_rounded,
            onPressed: () => context.push(AppRoutes.parkingPaymentFor(isGuard ? UserRole.guard : UserRole.resident, paymentId)),
          ),
        ],
      ],
    );
  }
}

/// Charge → payment → exit, all decided by the backend. Buttons are disabled
/// while a request is in flight, so an exit can't be submitted twice.
class _GuardExitPanel extends ConsumerStatefulWidget {
  const _GuardExitPanel({required this.session, required this.guard});

  final ParkingSession session;
  final GuardProfile guard;

  @override
  ConsumerState<_GuardExitPanel> createState() => _GuardExitPanelState();
}

class _GuardExitPanelState extends ConsumerState<_GuardExitPanel> {
  static const _methods = [PaymentMethod.cash, PaymentMethod.upiAtGate, PaymentMethod.cardAtGate];

  final _reference = TextEditingController();
  ParkingQuote? _quote;
  PaymentMethod _method = PaymentMethod.cash;
  bool _quoting = false;

  /// Shown inline (not as a snackbar) so it never covers the exit button.
  ParkingPayment? _recorded;

  ParkingSession get _session => widget.session;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _getCharge() async {
    setState(() => _quoting = true);
    try {
      final quote = await ref.read(parkingActionsProvider).quote(QuoteRequest.forSession(_session.id));
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _quoting = false);
    }
  }

  Future<void> _recordPayment(ParkingQuote quote) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Record ${quote.total.format()} received?',
      message: 'Confirm you collected ${quote.total.format()} by ${_method.label.toLowerCase()} from the driver of '
          '${_session.displayVehicleNumber}. The server issues the receipt.',
      confirmLabel: 'Record payment',
    );
    if (!confirmed || !mounted) return;
    try {
      final reference = _reference.text.trim();
      final payment = await ref.read(parkingActionsProvider).recordGatePayment(
            _session.id,
            GatePaymentRequest(quoteId: quote.id, method: _method, reference: reference.isEmpty ? null : reference),
          );
      if (!mounted) return;
      setState(() {
        _quote = null;
        _recorded = payment;
      });
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception.code == 'QUOTE_EXPIRED') setState(() => _quote = null);
      context.showError(exception);
    }
  }

  Future<void> _recordExit() async {
    final s = _session;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Record exit for ${s.displayVehicleNumber}?',
      message: [
        'The exit time is set by the server.',
        if (s.visitorName != null && s.visitorId != null) "${s.visitorName}'s visitor exit is recorded too.",
        if (s.slot != null) 'Slot ${s.slot!.number} becomes free.',
      ].join(' '),
      confirmLabel: 'Record exit',
    );
    if (!confirmed || !mounted) return;
    try {
      final closed = await ref.read(parkingActionsProvider).closeSession(s.id);
      if (!mounted) return;
      context.showMessage('Exit recorded at ${Formatters.time(closed.exitAt ?? DateTime.now())}.');
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      context.showError(exception);
      if (exception.code == 'PAYMENT_PENDING') await _getCharge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = _session;
    final busy = ref.watch(parkingBusyProvider);
    final exiting = busy.contains('exit-${s.id}');
    final paying = busy.contains('payment-${s.id}');
    if (!widget.guard.can(GuardPermission.vehicleEntry)) {
      return const InlineBanner(
        title: 'Permission required',
        message: 'Recording vehicle exits needs the "Vehicle entry" permission. Ask your supervisor.',
        tone: StatusTone.danger,
        icon: Icons.lock_outline_rounded,
      );
    }
    if (!widget.guard.isOnDuty) {
      return const InlineBanner(
        title: "You're off duty",
        message: 'Start your shift before recording exits or payments.',
        tone: StatusTone.warning,
        icon: Icons.do_not_disturb_on_outlined,
      );
    }
    final quote = _quote;
    final recorded = _recorded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Exit'),
        if (recorded != null) ...[
          InlineBanner(
            key: const ValueKey('payment-recorded'),
            title: 'Payment recorded',
            message: '${recorded.amount.format()}'
                '${recorded.method == null ? '' : ' by ${recorded.method!.label.toLowerCase()}'}'
                '${recorded.receipt == null ? '' : ' · receipt ${recorded.receipt!.receiptNumber}'}',
            tone: StatusTone.success,
            icon: Icons.check_circle_rounded,
            action: AppButton.text(
              label: 'View receipt',
              icon: Icons.receipt_long_rounded,
              onPressed: () => context.push(AppRoutes.guardParkingPayment(recorded.id)),
            ),
          ),
          Gaps.md,
        ],
        if (!s.exitAllowed) ...[
          InlineBanner(
            key: const ValueKey('exit-blocked'),
            title: 'Collect charges before exit',
            message: s.exitBlockedReason ?? 'The server reports outstanding charges for this vehicle.',
            tone: StatusTone.danger,
            icon: Icons.payments_rounded,
          ),
          Gaps.md,
          if (quote == null)
            AppButton.tonal(
              key: const ValueKey('get-charge'),
              label: 'Get current charge',
              icon: Icons.calculate_rounded,
              size: AppButtonSize.large,
              isLoading: _quoting,
              onPressed: _getCharge,
            )
          else ...[
            QuoteCard(quote: quote, title: 'Charge to collect'),
            Gaps.md,
            const FieldLabel('Collected by'),
            ChoiceChipBar<PaymentMethod>(
              wrap: true,
              large: true,
              options: [for (final m in _methods) ChipOption(value: m, label: m.label, icon: m.icon)],
              selected: _method,
              onSelected: (value) => setState(() => _method = value),
            ),
            if (_method != PaymentMethod.cash) ...[
              Gaps.sm,
              AppTextField(
                fieldKey: const ValueKey('payment-reference'),
                label: 'Transaction reference (optional)',
                controller: _reference,
                textCapitalization: TextCapitalization.characters,
                maxLength: 40,
              ),
            ],
            Gaps.md,
            AppButton(
              key: const ValueKey('record-payment'),
              label: 'Record ${quote.total.format()} payment',
              icon: Icons.check_circle_rounded,
              size: AppButtonSize.large,
              isLoading: paying,
              onPressed: paying ? null : () => _recordPayment(quote),
            ),
            Gaps.xs,
            Text(
              'Only record money you have received. The app never marks a payment as paid by itself.',
              style: theme.textTheme.bodySmall,
            ),
          ],
          Gaps.lg,
        ],
        AppButton(
          key: const ValueKey('record-exit'),
          label: 'Record exit',
          icon: Icons.logout_rounded,
          size: AppButtonSize.large,
          isLoading: exiting,
          onPressed: s.exitAllowed && !exiting ? _recordExit : null,
        ),
        if (!s.exitAllowed)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text('Exit unlocks after the server records the payment.', style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
