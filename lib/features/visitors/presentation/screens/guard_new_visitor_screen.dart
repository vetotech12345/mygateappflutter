import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/photo_picker_field.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../../shared/widgets/flat_picker_field.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor_repository.dart';
import '../visitor_ui.dart';

/// Guard registers a visitor at the gate; the resident is asked to approve.
class GuardNewVisitorScreen extends ConsumerStatefulWidget {
  const GuardNewVisitorScreen({super.key, this.initialVehicleNumber});

  /// Pre-filled when the guard comes from an unregistered vehicle check.
  final String? initialVehicleNumber;

  @override
  ConsumerState<GuardNewVisitorScreen> createState() => _GuardNewVisitorScreenState();
}

class _GuardNewVisitorScreenState extends ConsumerState<GuardNewVisitorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _purpose = TextEditingController();
  late final _vehicle = TextEditingController(text: widget.initialVehicleNumber ?? '');
  String _type = 'GUEST';
  FlatRef? _flat;
  String? _photoPath;
  bool _submitting = false;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _purpose.dispose();
    _vehicle.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final flat = _flat;
    if (flat == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final vehicle = _vehicle.text.trim().toUpperCase();
      final visitor = await ref.read(visitorActionsProvider).createRequest(NewVisitorRequest(
            name: _name.text.trim(),
            mobile: Validators.normalizeMobile(_mobile.text),
            typeCode: _type,
            flatId: flat.id,
            purpose: _purpose.text.trim(),
            photoPath: _photoPath,
            vehicleNumber: vehicle.isEmpty ? null : vehicle,
          ));
      if (!mounted) return;
      context.showMessage(context.l10n.requestSentTo(flat.label));
      context.pushReplacement(AppRoutes.guardVisitor(visitor.id));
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
    final reference = ref.watch(referenceDataOrDefaultsProvider);
    final guard = ref.watch(currentUserProvider)?.guard;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newVisitorTitle)),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('submit-visitor'),
          label: context.l10n.sendForApproval,
          icon: Icons.send_rounded,
          size: AppButtonSize.large,
          isLoading: _submitting,
          onPressed: _submit,
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (guard != null) ...[
                  InfoGroup(children: [
                    InfoRow(icon: Icons.sensor_door_outlined, label: context.l10n.gateLabel, value: context.l10n.yourAssignedGate(guard.gate.name)),
                  ]),
                  Gaps.lg,
                ],
                AppTextField(
                  fieldKey: const ValueKey('visitor-name'),
                  label: context.l10n.visitorName,
                  hint: context.l10n.fullNameHint,
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: AppConstants.nameMaxLength,
                  validator: (v) => Validators.personName(v, field: context.l10n.visitorName),
                  errorText: _fieldErrors['name'],
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('visitor-mobile'),
                  label: context.l10n.mobileNumber,
                  hint: '10-digit mobile',
                  controller: _mobile,
                  prefixText: '${AppConstants.countryCode}  ',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                  ],
                  validator: Validators.mobile,
                  errorText: _fieldErrors['mobile'],
                ),
                Gaps.lg,
                FieldLabel(context.l10n.visitorCategory),
                ChoiceChipBar<String>(
                  wrap: true,
                  large: true,
                  options: [
                    for (final type in reference.visitorTypes)
                      ChipOption(value: type.code, label: type.label, icon: visitorTypeIcon(type.code)),
                  ],
                  selected: _type,
                  onSelected: (value) => setState(() => _type = value),
                ),
                Gaps.xl,
                FlatPickerField(value: _flat, onChanged: (flat) => setState(() => _flat = flat)),
                Gaps.lg,
                FieldLabel(context.l10n.purposeOfVisit),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [for (final p in reference.visitPurposes) ChipOption(value: p, label: p)],
                  selected: reference.visitPurposes.contains(_purpose.text) ? _purpose.text : null,
                  onSelected: (value) => setState(() => _purpose.text = value),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('visitor-purpose'),
                  hint: context.l10n.orTypePurpose,
                  controller: _purpose,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.purposeMaxLength,
                  validator: (v) => Validators.text(v, field: context.l10n.purposeOfVisit, max: AppConstants.purposeMaxLength),
                  onChanged: (_) => setState(() {}),
                ),
                Gaps.sm,
                PhotoPickerField(
                  label: context.l10n.visitorPhoto,
                  path: _photoPath,
                  allowGallery: false,
                  helper: context.l10n.takeVisitorPhoto,
                  onChanged: (path) => setState(() => _photoPath = path),
                ),
                Gaps.lg,
                AppTextField(
                  label: context.l10n.vehicleNumberOptional,
                  hint: 'e.g. MH12 AB 1234',
                  controller: _vehicle,
                  textCapitalization: TextCapitalization.characters,
                  validator: Validators.optionalVehicleNumber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
