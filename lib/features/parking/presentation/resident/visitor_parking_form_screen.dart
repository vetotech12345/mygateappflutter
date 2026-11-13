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
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../../vehicles/domain/vehicle_type.dart';
import '../../../vehicles/presentation/widgets/vehicle_card.dart';
import '../../../visitors/application/visitor_providers.dart';
import '../../../visitors/domain/visitor.dart';
import '../../../visitors/domain/visitor_repository.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_widgets.dart';

enum _VisitorSource { registered, newVisitor }

/// Books parking for a visitor. A registered visitor (an invite or approved
/// gate request) is linked by id so no second visitor identity is created.
class VisitorParkingFormScreen extends ConsumerStatefulWidget {
  const VisitorParkingFormScreen({super.key, this.visitorId});

  final String? visitorId;

  @override
  ConsumerState<VisitorParkingFormScreen> createState() => _VisitorParkingFormScreenState();
}

class _VisitorParkingFormScreenState extends ConsumerState<VisitorParkingFormScreen> {
  static const _durations = [1, 2, 4, 6, 8, 12];
  static const VisitorListArgs _expectedVisitors = (scope: VisitorScope.expected, search: '', status: null, from: null);

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _vehicle = TextEditingController();
  final _purpose = TextEditingController();
  late _VisitorSource _source = widget.visitorId == null ? _VisitorSource.newVisitor : _VisitorSource.registered;
  Visitor? _visitor;
  VehicleType _vehicleType = VehicleType.car;
  String? _flatId;
  late DateTime _arrival = _defaultArrival();
  int _hours = AppConstants.defaultVisitorParkingHours;
  VisitorParkingType _parkingType = VisitorParkingType.visitor;
  ParkingAvailability? _availability;
  String? _unavailable;
  bool _checking = false;
  bool _submitting = false;
  bool _preselected = false;
  Map<String, String> _fieldErrors = const {};

  static DateTime _defaultArrival() {
    final soon = DateTime.now().add(const Duration(minutes: 30));
    final rounded = (soon.minute / 15).ceil() * 15;
    return DateTime(soon.year, soon.month, soon.day, soon.hour).add(Duration(minutes: rounded));
  }

  DateTime get _departure => _arrival.add(Duration(hours: _hours));

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _vehicle.dispose();
    _purpose.dispose();
    super.dispose();
  }

  void _selectVisitor(Visitor visitor) {
    setState(() {
      _visitor = visitor;
      _flatId = visitor.flat.id;
      _name.text = visitor.name;
      _mobile.text = visitor.mobile;
      _purpose.text = visitor.purpose;
      if (visitor.vehicleNumber != null) _vehicle.text = VehicleNumber.display(visitor.vehicleNumber);
      _clearResult();
    });
  }

  void _clearResult() {
    _availability = null;
    _unavailable = null;
  }

  Future<void> _pickArrival() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _arrival,
      firstDate: Formatters.startOfDay(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_arrival));
    if (time == null) return;
    setState(() {
      _arrival = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _clearResult();
    });
  }

  ParkingUsage get _usage => _parkingType == VisitorParkingType.paid ? ParkingUsage.paid : ParkingUsage.visitor;

  Future<void> _checkAvailability() async {
    setState(() {
      _checking = true;
      _clearResult();
    });
    try {
      final availability = await ref.read(parkingActionsProvider).availability(
            usage: _usage,
            vehicleType: _vehicleType,
            from: _arrival,
            until: _departure,
          );
      if (mounted) setState(() => _availability = availability);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _submit(List<FlatRef> flats) async {
    setState(() {
      _fieldErrors = const {};
      _unavailable = null;
    });
    if (_source == _VisitorSource.registered && _visitor == null) {
      context.showMessage('Choose one of your expected visitors, or switch to a new visitor.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final flatId = _flatId ?? (flats.length == 1 ? flats.first.id : null);
    if (flatId == null) {
      context.showMessage('Choose the destination flat.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final request = await ref.read(parkingActionsProvider).createVisitorRequest(NewVisitorParkingRequest(
            flatId: flatId,
            visitorId: _source == _VisitorSource.registered ? _visitor?.id : null,
            visitorName: _name.text,
            visitorMobile: Validators.normalizeMobile(_mobile.text),
            vehicleNumber: VehicleNumber.normalize(_vehicle.text),
            vehicleType: _vehicleType,
            expectedArrival: _arrival,
            expectedDeparture: _departure,
            purpose: _purpose.text,
            parkingType: _parkingType,
          ));
      if (!mounted) return;
      // The booking is done: stop the button spinner before showing the result.
      setState(() => _submitting = false);
      await showModalBottomSheet<void>(context: context, builder: (_) => _BookingResultSheet(request: request));
      if (mounted) context.pushReplacement(AppRoutes.residentVisitorParking);
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception.code == 'PARKING_UNAVAILABLE') {
        setState(() => _unavailable = exception.message);
        return;
      }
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
    final purposes = ref.watch(referenceDataOrDefaultsProvider).visitPurposes;
    final expected = (ref.watch(visitorListProvider(_expectedVisitors)).value?.items ?? const <Visitor>[])
        .where((v) => flats.contains(v.flat))
        .toList();
    final initialId = widget.visitorId;
    if (!_preselected && initialId != null) {
      final match = expected.where((v) => v.id == initialId).firstOrNull;
      if (match != null) {
        _preselected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _selectVisitor(match);
        });
      }
    }
    final maxHours = config?.maxVisitorParkingHours ?? 12;
    final durations = _durations.where((h) => h <= maxHours || _parkingType == VisitorParkingType.paid).toList();
    final paidEnabled = config?.paidParkingEnabled ?? false;
    final registered = _source == _VisitorSource.registered;

    return Scaffold(
      appBar: AppBar(title: const Text('Book visitor parking')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('submit-visitor-parking'),
          label: config?.visitorParkingAutoApprove ?? true ? 'Book parking' : 'Send request',
          icon: Icons.local_parking_rounded,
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
                SegmentedButton<_VisitorSource>(
                  segments: const [
                    ButtonSegment(
                      value: _VisitorSource.registered,
                      label: Text('Expected visitor', key: ValueKey('visitor-source-registered')),
                      icon: Icon(Icons.how_to_reg_rounded),
                    ),
                    ButtonSegment(
                      value: _VisitorSource.newVisitor,
                      label: Text('New visitor', key: ValueKey('visitor-source-new')),
                      icon: Icon(Icons.person_add_alt_1_rounded),
                    ),
                  ],
                  selected: {_source},
                  onSelectionChanged: (value) => setState(() {
                    _source = value.first;
                    _visitor = null;
                    _clearResult();
                  }),
                ),
                Gaps.lg,
                if (registered) ...[
                  const FieldLabel('Choose the visitor'),
                  if (expected.isEmpty)
                    InlineBanner(
                      message: 'No invited or approved visitors right now. Invite them first, or book for a new visitor.',
                      tone: StatusTone.info,
                      action: AppButton.tonal(
                        label: 'Invite visitor',
                        expand: false,
                        onPressed: () => context.push(AppRoutes.residentInvite),
                      ),
                    )
                  else
                    for (final visitor in expected) ...[
                      _VisitorOption(
                        visitor: visitor,
                        selected: _visitor?.id == visitor.id,
                        onTap: () => _selectVisitor(visitor),
                      ),
                      Gaps.sm,
                    ],
                  Gaps.md,
                ],
                if (!registered || _visitor != null) ...[
                  AppTextField(
                    fieldKey: const ValueKey('vp-name'),
                    label: 'Visitor name',
                    controller: _name,
                    readOnly: registered,
                    textCapitalization: TextCapitalization.words,
                    maxLength: AppConstants.nameMaxLength,
                    validator: (v) => Validators.personName(v, field: 'Visitor name'),
                    errorText: _fieldErrors['visitorName'],
                  ),
                  Gaps.sm,
                  AppTextField(
                    fieldKey: const ValueKey('vp-mobile'),
                    label: 'Visitor mobile',
                    controller: _mobile,
                    readOnly: registered,
                    prefixText: '${AppConstants.countryCode}  ',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                    ],
                    validator: Validators.mobile,
                    errorText: _fieldErrors['visitorMobile'],
                  ),
                  Gaps.sm,
                ],
                if (flats.length > 1 && !registered) ...[
                  const FieldLabel('Destination flat'),
                  ChoiceChipBar<String>(
                    wrap: true,
                    options: [for (final f in flats) ChipOption(value: f.id, label: f.label)],
                    selected: _flatId,
                    onSelected: (value) => setState(() => _flatId = value),
                  ),
                  Gaps.lg,
                ] else if (flats.isNotEmpty) ...[
                  Text(
                    'Destination: ${(_visitor?.flat ?? flats.firstWhere((f) => f.id == _flatId, orElse: () => flats.first)).label}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Gaps.md,
                ],
                const FieldLabel('Vehicle type'),
                VehicleTypeSelector(
                  value: _vehicleType,
                  onChanged: (type) => setState(() {
                    _vehicleType = type;
                    _clearResult();
                  }),
                ),
                Gaps.md,
                AppTextField(
                  fieldKey: const ValueKey('vp-vehicle'),
                  label: 'Vehicle number',
                  hint: 'e.g. MH 12 AB 1234',
                  controller: _vehicle,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]')),
                    const UpperCaseTextFormatter(),
                  ],
                  validator: (v) => VehicleNumber.validate(v, format: VehicleNumberFormat.generic),
                  errorText: _fieldErrors['vehicleNumber'],
                ),
                Gaps.sm,
                PickerTile(
                  label: 'Expected arrival',
                  value: Formatters.smartDateTime(_arrival),
                  icon: Icons.schedule_rounded,
                  onTap: _pickArrival,
                ),
                Gaps.md,
                const FieldLabel('Estimated duration'),
                ChoiceChipBar<int>(
                  wrap: true,
                  options: [for (final h in durations) ChipOption(value: h, label: '$h h')],
                  selected: _hours,
                  onSelected: (value) => setState(() {
                    _hours = value;
                    _clearResult();
                  }),
                ),
                Gaps.xs,
                Text('Expected departure: ${Formatters.smartDateTime(_departure)}', style: theme.textTheme.bodySmall),
                Gaps.lg,
                const FieldLabel('Visit purpose'),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [for (final p in purposes) ChipOption(value: p, label: p)],
                  selected: purposes.contains(_purpose.text) ? _purpose.text : null,
                  onSelected: (value) => setState(() => _purpose.text = value),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('vp-purpose'),
                  hint: 'Or type the purpose',
                  controller: _purpose,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.purposeMaxLength,
                  validator: (v) => Validators.text(v, field: 'Purpose', max: AppConstants.purposeMaxLength),
                  onChanged: (_) => setState(() {}),
                ),
                if (paidEnabled) ...[
                  const FieldLabel('Parking request type'),
                  SegmentedButton<VisitorParkingType>(
                    segments: const [
                      ButtonSegment(value: VisitorParkingType.visitor, label: Text('Visitor slot'), icon: Icon(Icons.people_alt_rounded)),
                      ButtonSegment(value: VisitorParkingType.paid, label: Text('Paid parking'), icon: Icon(Icons.payments_rounded)),
                    ],
                    selected: {_parkingType},
                    onSelectionChanged: (value) => setState(() {
                      _parkingType = value.first;
                      _clearResult();
                    }),
                  ),
                  if (_parkingType == VisitorParkingType.paid)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        'Charges are calculated by the server and collected from the visitor at the gate.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  Gaps.lg,
                ],
                AppButton.outlined(
                  key: const ValueKey('check-availability'),
                  label: 'Check availability',
                  icon: Icons.event_available_rounded,
                  isLoading: _checking,
                  onPressed: _checkAvailability,
                ),
                if (_availability != null) ...[
                  Gaps.md,
                  AvailabilityCard(availability: _availability!),
                ],
                if (_unavailable != null) ...[
                  Gaps.md,
                  InlineBanner(
                    key: const ValueKey('visitor-parking-unavailable'),
                    title: 'No slot available',
                    message: _unavailable!,
                    tone: StatusTone.danger,
                    icon: Icons.local_parking_rounded,
                  ),
                ],
                Gaps.md,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitorOption extends StatelessWidget {
  const _VisitorOption({required this.visitor, required this.selected, required this.onTap});

  final Visitor visitor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = visitor;
    final when = v.validFrom == null ? 'Approved' : 'Invited for ${Formatters.smartDateTime(v.validFrom!)}';
    return AppCard(
      key: ValueKey('vp-visitor-${v.id}'),
      onTap: onTap,
      accentTone: selected ? StatusTone.primary : null,
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          ToneIcon(icon: Icons.person_rounded, tone: selected ? StatusTone.primary : StatusTone.neutral, size: AppSizes.avatarSm),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.name, style: theme.textTheme.titleSmall),
                Text('$when · ${v.flat.label}', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
            color: selected ? theme.colorScheme.primary : theme.colorScheme.outline,
          ),
        ],
      ),
    );
  }
}

class _BookingResultSheet extends StatelessWidget {
  const _BookingResultSheet({required this.request});

  final ParkingRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = request;
    final approved = r.status == ParkingRequestStatus.approved;
    final visitor = r.visitor;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ToneIcon(
              icon: approved ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
              tone: approved ? StatusTone.success : StatusTone.warning,
              size: AppSizes.avatarLg,
            ),
            Gaps.md,
            Text(
              approved ? 'Visitor parking confirmed' : 'Request sent to the society office',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            Gaps.sm,
            Text(
              approved
                  ? 'Slot ${r.assignedSlot?.label ?? '-'} is held for ${visitor?.name ?? 'your visitor'}. Security has been told to expect ${r.displayVehicleNumber ?? 'the vehicle'}.'
                  : 'You will be notified when the office assigns a slot.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (visitor != null) ...[
              Gaps.md,
              Center(
                child: StatusChip(
                  label: '${Formatters.smartDateTime(visitor.expectedArrival)} – ${Formatters.time(visitor.expectedDeparture)}',
                  tone: StatusTone.info,
                  icon: Icons.schedule_rounded,
                ),
              ),
            ],
            if (r.quote != null) ...[
              Gaps.md,
              Text('Estimated charge ${r.quote!.total.format()}, collected at the gate.',
                  style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ],
            Gaps.xl,
            AppButton(label: 'Done', onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}
