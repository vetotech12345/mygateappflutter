import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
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
      appBar: AppBar(title: Text(context.l10n.parkingSession)),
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
                SectionHeader(title: context.l10n.details),
                _SessionInfo(session: session),
                Gaps.xl,
                SectionHeader(title: context.l10n.charges),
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
      if (s.flat != null) InfoRow(icon: Icons.door_front_door_outlined, label: context.l10n.flat, value: s.flat!.label),
      if (s.visitorName != null) InfoRow(icon: Icons.person_outline_rounded, label: context.l10n.visitorLabel, value: s.visitorName!),
      InfoRow(icon: Icons.local_parking_rounded, label: context.l10n.parkingSlot, value: s.slot?.label ?? context.l10n.notAssigned),
      if (s.permit != null) InfoRow(icon: Icons.confirmation_number_outlined, label: context.l10n.permit, value: s.permit!.permitNumber),
      InfoRow(
        icon: Icons.login_rounded,
        label: context.l10n.entry,
        value: [Formatters.smartDateTime(s.entryAt, now: now), if (s.entryGate != null) s.entryGate!.name].join(' · '),
      ),
      if (s.exitAt != null)
        InfoRow(
          icon: Icons.logout_rounded,
          label: context.l10n.exit,
          value: [Formatters.smartDateTime(s.exitAt!, now: now), if (s.exitGate != null) s.exitGate!.name].join(' · '),
        ),
      InfoRow(
        icon: Icons.timelapse_rounded,
        label: s.isInside ? context.l10n.insideFor : context.l10n.duration,
        value: Formatters.duration(s.durationAt(now)),
      ),
      if (s.validUntil != null)
        InfoRow(icon: Icons.event_busy_rounded, label: context.l10n.authorisedUntil, value: Formatters.smartDateTime(s.validUntil!, now: now)),
      if (s.recordedBy != null) InfoRow(icon: Icons.badge_outlined, label: context.l10n.recordedBy, value: s.recordedBy!),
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
      return InfoGroup(children: [
        InfoRow(icon: Icons.money_off_rounded, label: context.l10n.charges, value: context.l10n.noChargeForVehicle),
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
              label: context.l10n.rate,
              value: '${c.rate!.name} · ${c.rate!.amount.format()} ${c.rate!.billingUnit.label}',
            ),
          if (c.estimated != null && session.isInside)
            InfoRow(icon: Icons.calculate_outlined, label: context.l10n.dueNowEstimate, value: c.estimated!.format()),
          if (c.finalAmount != null) InfoRow(icon: Icons.receipt_long_outlined, label: context.l10n.paidSoFar, value: c.finalAmount!.format()),
          InfoRow(
            icon: Icons.payments_outlined,
            label: context.l10n.paymentStatus,
            value: c.paymentStatus.label,
            trailing: StatusChip(label: c.paymentStatus.label, tone: c.paymentStatus.tone, dense: true),
          ),
        ]),
        if (paymentId != null) ...[
          Gaps.md,
          AppButton.outlined(
            label: context.l10n.viewReceipt,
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
      title: context.l10n.recordAmountReceivedQuestion(quote.total.format()),
      message: context.l10n.confirmCollected(quote.total.format(), _method.label.toLowerCase(), _session.displayVehicleNumber),
      confirmLabel: context.l10n.recordPayment,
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
      title: context.l10n.recordExitForQuestion(s.displayVehicleNumber),
      message: [
        context.l10n.exitTimeByServer,
        if (s.visitorName != null && s.visitorId != null) context.l10n.visitorExitRecordedToo(s.visitorName!),
        if (s.slot != null) context.l10n.slotBecomesFree(s.slot!.number),
      ].join(' '),
      confirmLabel: context.l10n.recordExit,
    );
    if (!confirmed || !mounted) return;
    try {
      final closed = await ref.read(parkingActionsProvider).closeSession(s.id);
      if (!mounted) return;
      context.showMessage(context.l10n.exitRecordedAt(Formatters.time(closed.exitAt ?? DateTime.now())));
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
      return InlineBanner(
        title: context.l10n.permissionRequired,
        message: context.l10n.exitPermissionMessage,
        tone: StatusTone.danger,
        icon: Icons.lock_outline_rounded,
      );
    }
    if (!widget.guard.isOnDuty) {
      return InlineBanner(
        title: context.l10n.offDutyTitle,
        message: context.l10n.offDutyExitMessage,
        tone: StatusTone.warning,
        icon: Icons.do_not_disturb_on_outlined,
      );
    }
    final quote = _quote;
    final recorded = _recorded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: context.l10n.exit),
        if (recorded != null) ...[
          InlineBanner(
            key: const ValueKey('payment-recorded'),
            title: context.l10n.paymentRecorded,
            message: '${recorded.amount.format()}'
                '${recorded.method == null ? '' : ' by ${recorded.method!.label.toLowerCase()}'}'
                '${recorded.receipt == null ? '' : ' · receipt ${recorded.receipt!.receiptNumber}'}',
            tone: StatusTone.success,
            icon: Icons.check_circle_rounded,
            action: AppButton.text(
              label: context.l10n.viewReceipt,
              icon: Icons.receipt_long_rounded,
              onPressed: () => context.push(AppRoutes.guardParkingPayment(recorded.id)),
            ),
          ),
          Gaps.md,
        ],
        if (!s.exitAllowed) ...[
          InlineBanner(
            key: const ValueKey('exit-blocked'),
            title: context.l10n.collectChargesBeforeExit,
            message: s.exitBlockedReason ?? context.l10n.outstandingCharges,
            tone: StatusTone.danger,
            icon: Icons.payments_rounded,
          ),
          Gaps.md,
          if (quote == null)
            AppButton.tonal(
              key: const ValueKey('get-charge'),
              label: context.l10n.getCurrentCharge,
              icon: Icons.calculate_rounded,
              size: AppButtonSize.large,
              isLoading: _quoting,
              onPressed: _getCharge,
            )
          else ...[
            QuoteCard(quote: quote, title: context.l10n.chargeToCollect),
            Gaps.md,
            FieldLabel(context.l10n.collectedBy),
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
                label: context.l10n.transactionReferenceOptional,
                controller: _reference,
                textCapitalization: TextCapitalization.characters,
                maxLength: 40,
              ),
            ],
            Gaps.md,
            AppButton(
              key: const ValueKey('record-payment'),
              label: context.l10n.recordAmountPayment(quote.total.format()),
              icon: Icons.check_circle_rounded,
              size: AppButtonSize.large,
              isLoading: paying,
              onPressed: paying ? null : () => _recordPayment(quote),
            ),
            Gaps.xs,
            Text(
              context.l10n.onlyRecordReceived,
              style: theme.textTheme.bodySmall,
            ),
          ],
          Gaps.lg,
        ],
        AppButton(
          key: const ValueKey('record-exit'),
          label: context.l10n.recordExit,
          icon: Icons.logout_rounded,
          size: AppButtonSize.large,
          isLoading: exiting,
          onPressed: s.exitAllowed && !exiting ? _recordExit : null,
        ),
        if (!s.exitAllowed)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(context.l10n.exitUnlocksAfterPayment, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
