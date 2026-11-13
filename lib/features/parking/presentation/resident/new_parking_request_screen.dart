import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../vehicles/application/vehicle_providers.dart';
import '../../../vehicles/domain/vehicle.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../../vehicles/presentation/widgets/vehicle_card.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';

/// Request an additional permanent slot, a temporary permit or a monthly
/// paid permit. Visitor parking has its own form.
class NewParkingRequestScreen extends ConsumerStatefulWidget {
  const NewParkingRequestScreen({super.key, this.initialType, this.initialVehicleId});

  final ParkingRequestType? initialType;
  final String? initialVehicleId;

  @override
  ConsumerState<NewParkingRequestScreen> createState() => _NewParkingRequestScreenState();
}

class _NewParkingRequestScreenState extends ConsumerState<NewParkingRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();
  final _number = TextEditingController();
  late ParkingRequestType _type =
      widget.initialType == ParkingRequestType.visitorSlot ? ParkingRequestType.additionalSlot : (widget.initialType ?? ParkingRequestType.additionalSlot);
  late String? _vehicleId = widget.initialVehicleId;
  VehicleType _temporaryType = VehicleType.car;
  String? _flatId;
  String? _areaId;
  String? _rateId;
  late DateTime _from = Formatters.startOfDay(DateTime.now().add(const Duration(days: 1)));
  late DateTime _until = _from.add(const Duration(days: 7));
  ParkingQuote? _quote;
  bool _quoting = false;
  bool _submitting = false;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _reason.dispose();
    _number.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDate(DateTime initial, {DateTime? first}) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first ?? Formatters.startOfDay(DateTime.now()),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );

  Future<void> _estimate(Vehicle vehicle) async {
    final rateId = _rateId;
    if (rateId == null) {
      context.showMessage('Choose a monthly rate first.');
      return;
    }
    setState(() => _quoting = true);
    try {
      final quote = await ref.read(parkingActionsProvider).quote(QuoteRequest.estimate(
            rateId: rateId,
            vehicleType: vehicle.vehicleType,
            from: _from,
            until: _from.add(const Duration(days: 30)),
          ));
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _quoting = false);
    }
  }

  Future<void> _submit(List<FlatRef> flats) async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final flatId = _flatId ?? (flats.length == 1 ? flats.first.id : null);
    if (flatId == null) {
      context.showMessage('Choose your flat.');
      return;
    }
    final needsVehicle = _type != ParkingRequestType.temporaryPermit;
    if (needsVehicle && _vehicleId == null) {
      setState(() => _fieldErrors = {'vehicleId': 'Choose one of your approved vehicles'});
      return;
    }
    if (_type == ParkingRequestType.paidPermit && _rateId == null) {
      setState(() => _fieldErrors = {'rateId': 'Choose a monthly rate'});
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final request = await ref.read(parkingActionsProvider).createRequest(NewParkingRequest(
            type: _type,
            flatId: flatId,
            vehicleId: needsVehicle ? _vehicleId : null,
            vehicleNumber: needsVehicle ? null : VehicleNumber.normalize(_number.text),
            vehicleType: needsVehicle ? null : _temporaryType,
            preferredAreaId: _type == ParkingRequestType.additionalSlot ? _areaId : null,
            rateId: _type == ParkingRequestType.paidPermit ? _rateId : null,
            validFrom: _from,
            validUntil: _type == ParkingRequestType.temporaryPermit ? _until : null,
            reason: _reason.text,
          ));
      if (!mounted) return;
      context.showMessage('${request.referenceNumber} sent to the society office.');
      context.pushReplacement(AppRoutes.residentParkingRequests);
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _fieldErrors = exception.fieldErrors);
      }
      context.showError(exception);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final flats = ref.watch(currentUserProvider)?.resident?.flats ?? const <FlatRef>[];
    final config = ref.watch(parkingConfigProvider).value;
    final vehicles = ref.watch(myVehiclesProvider).value ?? const <Vehicle>[];
    final approved = vehicles.where((v) => v.isApproved).toList();
    final eligible = _type == ParkingRequestType.additionalSlot
        ? approved.where((v) => v.assignedSlot == null || v.id == _vehicleId).toList()
        : approved;
    final selectedVehicle = eligible.where((v) => v.id == _vehicleId).firstOrNull;
    final rates = ref.watch(parkingRatesProvider(selectedVehicle?.vehicleType)).value ?? const <ParkingRate>[];
    final monthlyRates = rates.where((r) => r.billingUnit == BillingUnit.monthly).toList();
    final residentAreas = config?.areasFor(ParkingUsage.resident) ?? const <ParkingArea>[];
    final maxDays = config?.maxTemporaryPermitDays ?? 30;

    final types = [
      ParkingRequestType.additionalSlot,
      ParkingRequestType.temporaryPermit,
      if (config?.paidParkingEnabled ?? false) ParkingRequestType.paidPermit,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('New parking request')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('submit-parking-request'),
          label: 'Send to society office',
          icon: Icons.send_rounded,
          size: AppButtonSize.large,
          isLoading: _submitting,
          onPressed: () => _submit(flats),
        ),
        children: [
          const ParkingDemoBanner(),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('What do you need?'),
                for (final type in types) ...[
                  _TypeOption(
                    type: type,
                    selected: _type == type,
                    onTap: () => setState(() {
                      _type = type;
                      _quote = null;
                    }),
                  ),
                  Gaps.sm,
                ],
                TextButton.icon(
                  onPressed: () => context.pushReplacement(AppRoutes.residentNewVisitorParking),
                  icon: const Icon(Icons.people_alt_outlined),
                  label: const Text('Booking for a visitor? Use visitor parking'),
                ),
                Gaps.md,
                if (flats.length > 1) ...[
                  const FieldLabel('Flat'),
                  ChoiceChipBar<String>(
                    wrap: true,
                    options: [for (final f in flats) ChipOption(value: f.id, label: f.label)],
                    selected: _flatId,
                    onSelected: (value) => setState(() => _flatId = value),
                  ),
                  Gaps.lg,
                ],
                if (_type == ParkingRequestType.temporaryPermit) ...[
                  const FieldLabel('Vehicle type'),
                  VehicleTypeSelector(value: _temporaryType, onChanged: (t) => setState(() => _temporaryType = t)),
                  Gaps.md,
                  AppTextField(
                    fieldKey: const ValueKey('temporary-vehicle-number'),
                    label: 'Vehicle number',
                    hint: 'e.g. KA 05 MN 4455',
                    controller: _number,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]')),
                      const UpperCaseTextFormatter(),
                    ],
                    validator: (v) => VehicleNumber.validate(v, format: VehicleNumberFormat.generic),
                    errorText: _fieldErrors['vehicleNumber'],
                  ),
                ] else ...[
                  const FieldLabel('Vehicle'),
                  if (eligible.isEmpty)
                    InlineBanner(
                      message: _type == ParkingRequestType.additionalSlot
                          ? 'You need an approved vehicle without a slot. Register a vehicle and wait for approval first.'
                          : 'You need an approved vehicle. Register one and wait for approval first.',
                      tone: StatusTone.warning,
                      action: AppButton.tonal(
                        label: 'My vehicles',
                        expand: false,
                        onPressed: () => context.push(AppRoutes.residentVehicles),
                      ),
                    )
                  else
                    ChoiceChipBar<String>(
                      wrap: true,
                      large: true,
                      options: [
                        for (final v in eligible)
                          ChipOption(value: v.id, label: v.displayNumber, icon: v.vehicleType.icon),
                      ],
                      selected: _vehicleId,
                      onSelected: (value) => setState(() {
                        _vehicleId = value;
                        _rateId = null;
                        _quote = null;
                      }),
                    ),
                  if (_fieldErrors['vehicleId'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(_fieldErrors['vehicleId']!,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                    ),
                ],
                Gaps.lg,
                if (_type == ParkingRequestType.additionalSlot && residentAreas.isNotEmpty) ...[
                  const FieldLabel('Preferred area (optional)'),
                  ChoiceChipBar<String?>(
                    wrap: true,
                    options: [
                      const ChipOption(value: null, label: 'Any'),
                      for (final a in residentAreas) ChipOption(value: a.id, label: a.name),
                    ],
                    selected: _areaId,
                    onSelected: (value) => setState(() => _areaId = value),
                  ),
                  Gaps.lg,
                ],
                if (_type == ParkingRequestType.paidPermit) ...[
                  const FieldLabel('Monthly rate'),
                  if (selectedVehicle == null)
                    Text('Choose a vehicle to see the rates that apply.', style: theme.textTheme.bodySmall)
                  else if (monthlyRates.isEmpty)
                    Text('No monthly rate applies to this vehicle.', style: theme.textTheme.bodySmall)
                  else
                    ChoiceChipBar<String>(
                      wrap: true,
                      options: [
                        for (final r in monthlyRates)
                          ChipOption(value: r.id, label: '${r.name} · ${r.amount.format()}'),
                      ],
                      selected: _rateId,
                      onSelected: (value) => setState(() {
                        _rateId = value;
                        _quote = null;
                      }),
                    ),
                  if (_fieldErrors['rateId'] != null)
                    Text(_fieldErrors['rateId']!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                  Gaps.lg,
                ],
                PickerTile(
                  label: _type == ParkingRequestType.temporaryPermit ? 'From' : 'Start date',
                  value: Formatters.weekdayDate(_from),
                  icon: Icons.event_rounded,
                  onTap: () async {
                    final picked = await _pickDate(_from);
                    if (picked == null) return;
                    setState(() {
                      _from = picked;
                      _quote = null;
                      if (!_until.isAfter(_from)) _until = _from.add(const Duration(days: 1));
                    });
                  },
                ),
                if (_type == ParkingRequestType.temporaryPermit) ...[
                  Gaps.md,
                  PickerTile(
                    label: 'Until',
                    value: Formatters.weekdayDate(_until),
                    icon: Icons.event_busy_rounded,
                    errorText: _until.difference(_from).inDays > maxDays ? 'At most $maxDays days' : null,
                    onTap: () async {
                      final picked = await _pickDate(_until, first: _from.add(const Duration(days: 1)));
                      if (picked != null) setState(() => _until = picked);
                    },
                  ),
                ],
                if (_type == ParkingRequestType.paidPermit && selectedVehicle != null) ...[
                  Gaps.lg,
                  if (_quote != null)
                    QuoteCard(quote: _quote!, title: 'First month estimate')
                  else
                    AppButton.outlined(
                      key: const ValueKey('get-estimate'),
                      label: 'Get fee estimate',
                      icon: Icons.calculate_rounded,
                      isLoading: _quoting,
                      onPressed: () => _estimate(selectedVehicle),
                    ),
                ],
                Gaps.lg,
                AppTextField(
                  fieldKey: const ValueKey('parking-reason'),
                  label: 'Reason',
                  hint: 'Tell the society office why you need it',
                  controller: _reason,
                  maxLines: 3,
                  maxLength: AppConstants.parkingReasonMaxLength,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => Validators.text(v, field: 'Reason', min: 3, max: AppConstants.parkingReasonMaxLength),
                  errorText: _fieldErrors['reason'],
                ),
                const InlineBanner(
                  message: 'The society office reviews every request and assigns slots. You will get a notification '
                      'when it is decided.',
                  tone: StatusTone.info,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({required this.type, required this.selected, required this.onTap});

  final ParkingRequestType type;
  final bool selected;
  final VoidCallback onTap;

  String get _description => switch (type) {
        ParkingRequestType.additionalSlot => 'A permanent slot for one of your approved vehicles',
        ParkingRequestType.temporaryPermit => 'Short-term parking for a guest or rented vehicle',
        ParkingRequestType.paidPermit => 'A monthly permit in the paid parking area',
        ParkingRequestType.visitorSlot => 'Parking for a visitor',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: AppCard(
        key: ValueKey('request-type-${type.name}'),
        onTap: onTap,
        accentTone: selected ? StatusTone.primary : null,
        child: Row(
          children: [
            ToneIcon(icon: type.icon, tone: selected ? StatusTone.primary : StatusTone.neutral),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.label, style: theme.textTheme.titleSmall),
                  Text(_description, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? theme.colorScheme.primary : theme.colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
