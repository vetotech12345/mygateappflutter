import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../../vehicles/presentation/widgets/vehicle_card.dart';
import '../../../visitors/presentation/visitor_ui.dart';
import '../../application/parking_providers.dart';
import '../../domain/guard_parking.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';
import 'guard_parking_gate.dart';

/// Gate workflow: type the number → the server verifies vehicle, society,
/// gate and parking rules → the guard confirms the physical entry → the
/// server records it. A number existing is never enough on its own.
class VehicleEntryScreen extends StatelessWidget {
  const VehicleEntryScreen({super.key, this.initialVehicle});

  final String? initialVehicle;

  @override
  Widget build(BuildContext context) =>
      GuardParkingGate(title: CurrentStrings.value.vehicleEntryTitle, child: _VehicleEntryBody(initialVehicle: initialVehicle));
}

class _VehicleEntryBody extends ConsumerStatefulWidget {
  const _VehicleEntryBody({this.initialVehicle});

  final String? initialVehicle;

  @override
  ConsumerState<_VehicleEntryBody> createState() => _VehicleEntryBodyState();
}

class _VehicleEntryBodyState extends ConsumerState<_VehicleEntryBody> {
  final _formKey = GlobalKey<FormState>();
  late final _number = TextEditingController(
    text: widget.initialVehicle == null ? '' : VehicleNumber.display(widget.initialVehicle),
  );
  VehicleVerification? _result;
  ParkingSession? _entered;
  String? _expiredMessage;
  String? _rateId;
  ParkingQuote? _estimate;
  bool _estimating = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _reset({bool clearNumber = false}) {
    setState(() {
      _result = null;
      _entered = null;
      _expiredMessage = null;
      _rateId = null;
      _estimate = null;
      if (clearNumber) _number.clear();
    });
  }

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    _reset();
    try {
      final result = await ref.read(parkingActionsProvider).verify(VehicleNumber.normalize(_number.text));
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) context.showError(error);
    }
  }

  Future<void> _confirmEntry(VehicleVerification v, {ParkingRate? paidRate}) async {
    final gate = ref.read(currentUserProvider)?.guard?.gate.name ?? context.l10n.theGate;
    final confirmed = await showConfirmDialog(
      context,
      title: paidRate == null ? context.l10n.confirmEntryQuestion : context.l10n.startPaidParkingQuestion,
      message: [
        context.l10n.confirmEnteringThrough(v.displayVehicleNumber, gate),
        if (paidRate == null && v.slot != null) context.l10n.directToSlot(v.slot!.label),
        if (paidRate != null) context.l10n.chargesCalculatedAtExit(paidRate.amount.format(), paidRate.billingUnit.label),
      ].join(' '),
      confirmLabel: paidRate == null ? context.l10n.recordEntry : context.l10n.startPaidParking,
    );
    if (!confirmed || !mounted) return;
    try {
      final session = await ref.read(parkingActionsProvider).recordEntry(VehicleEntryRequest(
            verificationId: v.verificationId,
            vehicleNumber: v.vehicleNumber,
            entryType: paidRate != null ? VehicleCategory.paid : (v.category ?? VehicleCategory.visitor),
            visitorId: v.visitor?.visitorId,
            parkingRequestId: v.parkingRequestId,
            rateId: paidRate?.id,
            slotId: paidRate == null ? v.slot?.id : null,
          ));
      if (!mounted) return;
      setState(() {
        _entered = session;
        _result = null;
      });
      context.showMessage(context.l10n.entryRecordedFor(session.displayVehicleNumber));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception.code == 'VERIFICATION_EXPIRED') {
        setState(() {
          _result = null;
          _expiredMessage = exception.message;
        });
      } else if (exception.code == 'SESSION_ALREADY_ACTIVE') {
        context.showError(exception);
        await _verify();
        return;
      }
      context.showError(exception);
    }
  }

  Future<void> _estimatePaid(ParkingRate rate) async {
    setState(() => _estimating = true);
    try {
      final now = DateTime.now();
      final quote = await ref.read(parkingActionsProvider).quote(QuoteRequest.estimate(
            rateId: rate.id,
            vehicleType: rate.vehicleType ?? VehicleType.car,
            from: now,
            until: now.add(const Duration(hours: 2)),
          ));
      if (mounted) setState(() => _estimate = quote);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _estimating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = ref.watch(parkingBusyProvider);
    final verifying = busy.contains('verify');
    final result = _result;
    final entered = _entered;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.vehicleEntryTitle)),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            const ParkingDemoBanner(),
            const OffDutyBanner(),
            Form(
              key: _formKey,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FieldLabel(context.l10n.vehicleNumber),
                    TextFormField(
                      key: const ValueKey('entry-vehicle-number'),
                      controller: _number,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 2),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]')),
                        const UpperCaseTextFormatter(),
                        LengthLimitingTextInputFormatter(VehicleNumber.maxLength + 4),
                      ],
                      decoration: const InputDecoration(hintText: 'MH 12 AB 1234', prefixIcon: Icon(Icons.pin_rounded)),
                      validator: (v) => VehicleNumber.validate(v, format: VehicleNumberFormat.generic),
                      onFieldSubmitted: (_) => _verify(),
                    ),
                    Gaps.md,
                    AppButton(
                      key: const ValueKey('verify-vehicle'),
                      label: context.l10n.verifyVehicle,
                      icon: Icons.verified_user_rounded,
                      size: AppButtonSize.large,
                      isLoading: verifying,
                      onPressed: _verify,
                    ),
                    Gaps.sm,
                    Text(
                      context.l10n.serverChecksNote,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            Gaps.lg,
            if (_expiredMessage != null) ...[
              InlineBanner(
                title: context.l10n.verifyAgain,
                message: _expiredMessage!,
                tone: StatusTone.warning,
                icon: Icons.history_toggle_off_rounded,
              ),
              Gaps.lg,
            ],
            if (entered != null)
              _EntryRecordedCard(session: entered, onNext: () => _reset(clearNumber: true)),
            if (result != null) ...[
              _VerificationCard(result: result),
              Gaps.lg,
              ..._actionsFor(result, busy),
            ],
            Gaps.xl,
          ],
        ),
      ),
    );
  }

  List<Widget> _actionsFor(VehicleVerification v, Set<String> busy) {
    final entering = busy.contains('entry-${v.verificationId}');
    final onDuty = ref.watch(currentUserProvider)?.guard?.isOnDuty ?? false;
    final widgets = <Widget>[];
    switch (v.decision) {
      case VerificationDecision.allowed:
        widgets.add(AppButton(
          key: const ValueKey('confirm-entry'),
          label: context.l10n.confirmEntry,
          icon: Icons.login_rounded,
          size: AppButtonSize.large,
          isLoading: entering,
          onPressed: onDuty && !entering ? () => _confirmEntry(v) : null,
        ));
      case VerificationDecision.alreadyInside:
        final session = v.activeSession;
        if (session != null) {
          widgets.add(AppButton.tonal(
            key: const ValueKey('open-active-session'),
            label: context.l10n.openSessionRecordExit,
            icon: Icons.logout_rounded,
            size: AppButtonSize.large,
            onPressed: () => context.push(AppRoutes.guardParkingSession(session.id)),
          ));
        }
      case VerificationDecision.needsVisitorApproval:
        final visitor = v.visitor;
        widgets.add(AppButton.tonal(
          label: visitor == null ? context.l10n.statPendingApprovals : context.l10n.openVisitorRequest,
          icon: Icons.how_to_reg_rounded,
          size: AppButtonSize.large,
          onPressed: () => context.push(visitor == null
              ? Uri(path: AppRoutes.guardApprovals, queryParameters: {'tab': 'pending'}).toString()
              : AppRoutes.guardVisitor(visitor.visitorId)),
        ));
      case VerificationDecision.notRegistered:
        widgets.add(AppButton.tonal(
          key: const ValueKey('register-visitor-vehicle'),
          label: context.l10n.registerVisitorForApproval,
          icon: Icons.person_add_alt_1_rounded,
          size: AppButtonSize.large,
          onPressed: () => context.push(
            Uri(path: AppRoutes.guardNewVisitor, queryParameters: {'vehicle': v.vehicleNumber}).toString(),
          ),
        ));
      case VerificationDecision.denied:
        widgets.add(InlineBanner(
          title: context.l10n.doNotAllowEntry,
          message: context.l10n.serverNotAuthorised,
          tone: StatusTone.danger,
          icon: Icons.gpp_bad_rounded,
        ));
    }
    if (v.paidParkingOffered && v.rates.isNotEmpty) {
      widgets
        ..add(Gaps.xl)
        ..addAll(_paidParking(v, entering, onDuty));
    }
    return widgets;
  }

  List<Widget> _paidParking(VehicleVerification v, bool entering, bool onDuty) {
    final theme = Theme.of(context);
    final rate = v.rates.where((r) => r.id == _rateId).firstOrNull;
    return [
      SectionHeader(title: context.l10n.paidParking, subtitle: context.l10n.ratesBySociety),
      ChoiceChipBar<String>(
        wrap: true,
        large: true,
        options: [
          for (final r in v.rates)
            ChipOption(value: r.id, label: '${r.name} · ${r.amount.format()} ${r.billingUnit.label}', icon: vehicleTypeIcon(r.vehicleType)),
        ],
        selected: _rateId,
        onSelected: (value) => setState(() {
          _rateId = value;
          _estimate = null;
        }),
      ),
      if (rate != null) ...[
        Gaps.md,
        if (rate.description != null) Text(rate.description!, style: theme.textTheme.bodySmall),
        if (_estimate != null)
          QuoteCard(quote: _estimate!, title: context.l10n.estimateTwoHours)
        else
          AppButton.outlined(
            label: context.l10n.showEstimateTwoHours,
            icon: Icons.calculate_rounded,
            isLoading: _estimating,
            onPressed: () => _estimatePaid(rate),
          ),
        Gaps.md,
        AppButton(
          key: const ValueKey('start-paid-parking'),
          label: context.l10n.startPaidParking,
          icon: Icons.payments_rounded,
          size: AppButtonSize.large,
          isLoading: entering,
          onPressed: onDuty && !entering ? () => _confirmEntry(v, paidRate: rate) : null,
        ),
      ],
    ];
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.result});

  final VehicleVerification result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = result;
    final decision = v.decision;
    final visitor = v.visitor;
    return AppCard(
      key: ValueKey('verification-${decision.name}'),
      accentTone: decision.tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: decision.icon, tone: decision.tone, size: AppSizes.avatarLg - 8),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(liveRegion: true, child: Text(decision.label, style: theme.textTheme.titleLarge)),
                    Text(v.summary, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          Gaps.md,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              VehiclePlate(number: v.vehicleNumber, large: true),
              if (v.category != null) StatusChip(label: v.category!.label, tone: v.category!.tone, icon: v.category!.icon),
            ],
          ),
          if (v.flat != null || v.slot != null || v.permit != null || v.validUntil != null || visitor != null) ...[
            const Divider(height: AppSpacing.xl),
            if (v.flat != null) InfoRow(icon: Icons.door_front_door_outlined, label: context.l10n.flat, value: v.flat!.label),
            if (visitor != null)
              InfoRow(
                icon: Icons.person_outline_rounded,
                label: context.l10n.visitorLabel,
                value: visitor.name,
                trailing: StatusChip(label: visitor.status.label, tone: visitor.status.tone, dense: true),
              ),
            if (v.slot != null) InfoRow(icon: Icons.local_parking_rounded, label: context.l10n.slot, value: v.slot!.label),
            if (v.permit != null)
              InfoRow(
                icon: Icons.confirmation_number_outlined,
                label: context.l10n.permit,
                value: [v.permit!.permitNumber, if (v.permit!.type != null) v.permit!.type!.label].join(' · '),
              ),
            if (v.validUntil != null)
              InfoRow(icon: Icons.event_busy_rounded, label: context.l10n.allowedUntil, value: Formatters.smartDateTime(v.validUntil!)),
          ],
          for (final reason in v.reasons) _Bullet(text: reason, tone: StatusTone.danger, icon: Icons.error_outline_rounded),
          for (final warning in v.warnings) _Bullet(text: warning, tone: StatusTone.warning, icon: Icons.warning_amber_rounded),
          if (v.expiresAt != null && v.canEnter)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(context.l10n.checkValidUntil(Formatters.time(v.expiresAt!)), style: theme.textTheme.bodySmall),
            ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, required this.tone, required this.icon});

  final String text;
  final StatusTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = tone.resolve(context).solid;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.iconSm, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _EntryRecordedCard extends StatelessWidget {
  const _EntryRecordedCard({required this.session, required this.onNext});

  final ParkingSession session;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = session;
    return AppCard(
      key: const ValueKey('entry-recorded'),
      accentTone: StatusTone.success,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ToneIcon(icon: Icons.check_circle_rounded, tone: StatusTone.success, size: AppSizes.avatarLg - 8),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(liveRegion: true, child: Text(context.l10n.entryRecordedTitle, style: theme.textTheme.titleLarge)),
                    Text(context.l10n.atServerTime(Formatters.time(s.entryAt)), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          Gaps.md,
          Center(child: VehiclePlate(number: s.vehicleNumber, large: true)),
          Gaps.md,
          InfoRow(icon: Icons.local_parking_rounded, label: context.l10n.assignedSlot, value: s.slot?.label ?? context.l10n.anyFreeSlot),
          if (s.validUntil != null)
            InfoRow(icon: Icons.event_busy_rounded, label: context.l10n.validParkingPeriod, value: context.l10n.untilTime(Formatters.smartDateTime(s.validUntil!))),
          InfoRow(icon: s.category.icon, label: context.l10n.type, value: s.category.label),
          if (s.visitorId != null)
            Text(context.l10n.visitorCheckInRecorded, style: theme.textTheme.bodySmall),
          if (s.charges.rate != null)
            Text(context.l10n.chargesCollectedAtExit(s.charges.rate!.amount.format(), s.charges.rate!.billingUnit.label),
                style: theme.textTheme.bodySmall),
          Gaps.lg,
          Row(
            children: [
              Expanded(
                child: AppButton.outlined(
                  label: context.l10n.openSession,
                  onPressed: () => context.push(AppRoutes.guardParkingSession(s.id)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(key: const ValueKey('next-vehicle'), label: 'Next vehicle', onPressed: onNext),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
