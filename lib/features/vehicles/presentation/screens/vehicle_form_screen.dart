import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../parking/application/parking_providers.dart';
import '../../../parking/presentation/shared/parking_widgets.dart';
import '../../application/vehicle_providers.dart';
import '../../domain/vehicle.dart';
import '../../domain/vehicle_number.dart';
import '../../domain/vehicle_type.dart';
import '../widgets/vehicle_card.dart';

/// Add a vehicle, or edit one when [vehicleId] is given.
class VehicleFormScreen extends ConsumerWidget {
  const VehicleFormScreen({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = vehicleId;
    if (id == null) return const _VehicleForm(initial: null);
    return AsyncValueView<Vehicle>(
      value: ref.watch(vehicleDetailProvider(id)),
      onRetry: () => ref.invalidate(vehicleDetailProvider(id)),
      loading: const Scaffold(body: Center(child: CircularProgressIndicator())),
      data: (vehicle) => _VehicleForm(initial: vehicle),
    );
  }
}

class _VehicleForm extends ConsumerStatefulWidget {
  const _VehicleForm({required this.initial});

  final Vehicle? initial;

  @override
  ConsumerState<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<_VehicleForm> {
  static const _colors = ['White', 'Black', 'Silver', 'Grey', 'Red', 'Blue'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _number;
  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _color;
  late VehicleType _type;
  String? _flatId;
  bool _nonStandard = false;
  bool _submitForApproval = true;
  bool _saving = false;
  Map<String, String> _fieldErrors = const {};

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    _number = TextEditingController(text: v == null ? '' : VehicleNumber.display(v.registrationNumber));
    _make = TextEditingController(text: v?.make ?? '');
    _model = TextEditingController(text: v?.model ?? '');
    _color = TextEditingController(text: v?.color ?? '');
    _type = v?.vehicleType ?? VehicleType.car;
    _flatId = v?.flat.id;
    if (v != null && !VehicleNumber.isValid(v.registrationNumber, VehicleNumberFormat.india)) _nonStandard = true;
  }

  @override
  void dispose() {
    _number.dispose();
    _make.dispose();
    _model.dispose();
    _color.dispose();
    super.dispose();
  }

  VehicleNumberFormat get _societyFormat =>
      ref.read(parkingConfigProvider).value?.vehicleNumberFormat ?? VehicleNumberFormat.india;

  VehicleNumberFormat get _format => _nonStandard ? VehicleNumberFormat.generic : _societyFormat;

  Future<void> _save(List<FlatRef> flats) async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final flatId = _flatId ?? (flats.length == 1 ? flats.first.id : null);
    if (flatId == null) {
      context.showMessage('Choose the flat this vehicle belongs to.');
      return;
    }
    FocusScope.of(context).unfocus();
    final actions = ref.read(vehicleActionsProvider);
    final number = VehicleNumber.normalize(_number.text);
    final initial = widget.initial;
    try {
      if (initial == null) {
        setState(() => _saving = true);
        final vehicle = await actions.create(VehicleDraft(
          registrationNumber: number,
          vehicleType: _type,
          flatId: flatId,
          make: _make.text,
          model: _model.text,
          color: _color.text,
          submitForApproval: _submitForApproval,
        ));
        if (!mounted) return;
        context.showMessage(_submitForApproval
            ? '${vehicle.displayNumber} sent to the society office for approval.'
            : '${vehicle.displayNumber} saved. Send it for approval when ready.');
        context.pushReplacement(AppRoutes.residentVehicle(vehicle.id));
        return;
      }
      String? changed(String value, String? old) => value.trim() == (old ?? '') ? null : value.trim();
      final update = VehicleUpdate(
        registrationNumber: number == initial.registrationNumber ? null : number,
        vehicleType: _type == initial.vehicleType ? null : _type,
        make: changed(_make.text, initial.make),
        model: changed(_model.text, initial.model),
        color: changed(_color.text, initial.color),
      );
      if (update.changesIdentityOf(initial) && initial.status == VehicleRegistrationStatus.approved) {
        final proceed = await showConfirmDialog(
          context,
          title: 'Send for approval again?',
          message: 'Changing the number or type of an approved vehicle sends it back to the society office. '
              'Its slot cannot be used until it is approved again.',
          confirmLabel: 'Save changes',
        );
        if (!proceed || !mounted) return;
      }
      setState(() => _saving = true);
      await actions.update(initial.id, update);
      if (!mounted) return;
      context.showMessage('Vehicle details saved.');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _fieldErrors = exception.fieldErrors);
      } else if (exception.code == 'VEHICLE_ALREADY_REGISTERED') {
        setState(() => _fieldErrors = {'registrationNumber': 'Already registered in this society'});
      }
      context.showError(exception);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final flats = ref.watch(currentUserProvider)?.resident?.flats ?? const <FlatRef>[];
    ref.watch(parkingConfigProvider);
    final societyFormat = _societyFormat;
    final busy = _saving;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit vehicle' : 'Add vehicle')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('save-vehicle'),
          label: _isEditing ? 'Save changes' : 'Register vehicle',
          icon: _isEditing ? Icons.save_rounded : Icons.directions_car_filled_rounded,
          size: AppButtonSize.large,
          isLoading: busy,
          onPressed: () => _save(flats),
        ),
        children: [
          const ParkingDemoBanner(),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isEditing || flats.length <= 1)
                  InfoGroup(children: [
                    InfoRow(
                      icon: Icons.door_front_door_outlined,
                      label: 'Flat',
                      value: widget.initial?.flat.label ?? (flats.isEmpty ? '—' : flats.first.label),
                    ),
                  ])
                else ...[
                  const FieldLabel('Flat'),
                  ChoiceChipBar<String>(
                    wrap: true,
                    large: true,
                    options: [for (final f in flats) ChipOption(value: f.id, label: f.label)],
                    selected: _flatId,
                    onSelected: (value) => setState(() => _flatId = value),
                  ),
                ],
                Gaps.lg,
                const FieldLabel('Vehicle type'),
                VehicleTypeSelector(value: _type, onChanged: (type) => setState(() => _type = type)),
                Gaps.lg,
                AppTextField(
                  fieldKey: const ValueKey('vehicle-number'),
                  label: 'Registration number',
                  hint: _format == VehicleNumberFormat.india ? 'e.g. MH 12 AB 1234' : 'As shown on the plate',
                  helperText: 'As printed on the registration certificate (RC)',
                  controller: _number,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 \-]')),
                    const UpperCaseTextFormatter(),
                    LengthLimitingTextInputFormatter(VehicleNumber.maxLength + 4),
                  ],
                  validator: (value) => VehicleNumber.validate(value, format: _format),
                  errorText: _fieldErrors['registrationNumber'],
                ),
                if (societyFormat == VehicleNumberFormat.india)
                  SwitchListTile(
                    key: const ValueKey('non-standard-plate'),
                    contentPadding: EdgeInsets.zero,
                    value: _nonStandard,
                    onChanged: (value) => setState(() => _nonStandard = value),
                    title: const Text('Temporary or non-Indian registration'),
                    subtitle: const Text('Skips the Indian format check; the society office still verifies it'),
                  ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('vehicle-make'),
                  label: 'Make',
                  hint: 'e.g. Hyundai',
                  controller: _make,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.vehicleMakeMaxLength,
                  validator: (v) => Validators.text(v, field: 'Make', max: AppConstants.vehicleMakeMaxLength),
                  errorText: _fieldErrors['make'],
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('vehicle-model'),
                  label: 'Model',
                  hint: 'e.g. Creta',
                  controller: _model,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.vehicleModelMaxLength,
                  validator: (v) => Validators.text(v, field: 'Model', max: AppConstants.vehicleModelMaxLength),
                  errorText: _fieldErrors['model'],
                ),
                Gaps.sm,
                const FieldLabel('Colour'),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [for (final c in _colors) ChipOption(value: c, label: c)],
                  selected: _colors.contains(_color.text) ? _color.text : null,
                  onSelected: (value) => setState(() => _color.text = value),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('vehicle-color'),
                  hint: 'Or type the colour',
                  controller: _color,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.vehicleColorMaxLength,
                  onChanged: (_) => setState(() {}),
                ),
                if (!_isEditing)
                  SwitchListTile(
                    key: const ValueKey('submit-for-approval'),
                    contentPadding: EdgeInsets.zero,
                    value: _submitForApproval,
                    onChanged: (value) => setState(() => _submitForApproval = value),
                    title: const Text('Send for approval now'),
                    subtitle: const Text('You can also save it and send it later'),
                  ),
                Gaps.md,
                const InlineBanner(
                  message: 'The society office verifies ownership against your RC before the vehicle can use a slot. '
                      'Until then security treats it as unregistered.',
                  tone: StatusTone.info,
                  icon: Icons.verified_user_outlined,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
