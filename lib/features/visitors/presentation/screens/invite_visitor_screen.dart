import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../../domain/visitor_repository.dart';
import '../visitor_ui.dart';
import '../widgets/invite_code_card.dart';

enum _Day { today, tomorrow, custom }

/// Resident pre-approves a visitor and gets a one-time invite code.
class InviteVisitorScreen extends ConsumerStatefulWidget {
  const InviteVisitorScreen({super.key});

  @override
  ConsumerState<InviteVisitorScreen> createState() => _InviteVisitorScreenState();
}

class _InviteVisitorScreenState extends ConsumerState<InviteVisitorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _purpose = TextEditingController();
  final _vehicle = TextEditingController();
  String _type = 'GUEST';
  FlatRef? _flat;
  _Day _day = _Day.today;
  DateTime? _customDate;
  bool _allDay = true;
  TimeOfDay _from = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(minutes: 30)));
  TimeOfDay _to = const TimeOfDay(hour: 22, minute: 0);
  int _guests = 1;
  bool _submitting = false;
  String? _windowError;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _purpose.dispose();
    _vehicle.dispose();
    super.dispose();
  }

  DateTime get _date {
    final today = Formatters.startOfDay(DateTime.now());
    return switch (_day) {
      _Day.today => today,
      _Day.tomorrow => today.add(const Duration(days: 1)),
      _Day.custom => _customDate ?? today,
    };
  }

  (DateTime, DateTime) get _window {
    final date = _date;
    final now = DateTime.now();
    if (_allDay) {
      final start = Formatters.isSameDay(date, now) ? now : date;
      return (start, date.add(const Duration(hours: 23, minutes: 59)));
    }
    return (
      date.add(Duration(hours: _from.hour, minutes: _from.minute)),
      date.add(Duration(hours: _to.hour, minutes: _to.minute)),
    );
  }

  String? _validateWindow(Duration maxValidity) {
    final (from, until) = _window;
    if (!until.isAfter(from)) return 'The end time must be after the start time.';
    if (!until.isAfter(DateTime.now())) return 'This time window has already passed.';
    if (until.difference(from) > maxValidity) return 'Invites can be valid for at most ${Formatters.duration(maxValidity)}.';
    return null;
  }

  Future<void> _pickDate() async {
    final today = Formatters.startOfDay(DateTime.now());
    final maxDays = ref.read(referenceDataOrDefaultsProvider).maxInviteValidity.inDays.clamp(1, 30);
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate ?? today,
      firstDate: today,
      lastDate: today.add(Duration(days: maxDays)),
    );
    if (picked != null) {
      setState(() {
        _customDate = picked;
        _day = _Day.custom;
      });
    }
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(context: context, initialTime: start ? _from : _to);
    if (picked == null) return;
    setState(() {
      if (start) {
        _from = picked;
      } else {
        _to = picked;
      }
      _windowError = null;
    });
  }

  Future<void> _submit(FlatRef flat) async {
    final reference = ref.read(referenceDataOrDefaultsProvider);
    final windowError = _validateWindow(reference.maxInviteValidity);
    setState(() => _windowError = windowError);
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || windowError != null) return;

    final (from, until) = _window;
    final vehicle = _vehicle.text.trim().toUpperCase();
    setState(() => _submitting = true);
    try {
      final visitor = await ref.read(visitorActionsProvider).invite(VisitorInvite(
            name: _name.text.trim(),
            mobile: Validators.normalizeMobile(_mobile.text),
            typeCode: _type,
            flatId: flat.id,
            purpose: _purpose.text.trim().isEmpty ? 'Personal visit' : _purpose.text.trim(),
            validFrom: from,
            validUntil: until,
            guestCount: _guests,
            vehicleNumber: vehicle.isEmpty ? null : vehicle,
          ));
      if (!mounted) return;
      await _showSuccess(visitor);
      if (mounted) context.go(Uri(path: AppRoutes.residentVisitors, queryParameters: {'tab': 'expected'}).toString());
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _showSuccess(Visitor visitor) {
    final societyName = ref.read(currentUserProvider)?.society?.name;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Invite created', style: Theme.of(context).textTheme.titleLarge),
              Gaps.xs,
              Text('Share this code with ${visitor.name}.', style: Theme.of(context).textTheme.bodyMedium),
              Gaps.lg,
              InviteCodeCard(visitor: visitor, societyName: societyName),
              Gaps.lg,
              AppButton(
                label: 'Copy invite message',
                icon: Icons.copy_rounded,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: InviteCodeCard.shareText(visitor, societyName)));
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
              Gaps.sm,
              AppButton.text(label: 'Done', expand: true, onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final resident = user?.resident;
    if (resident == null) return const Scaffold(body: LoadingView());
    final flat = _flat ?? resident.primaryFlat;
    final reference = ref.watch(referenceDataOrDefaultsProvider);
    final (from, until) = _window;

    return Scaffold(
      appBar: AppBar(title: const Text('Invite a visitor')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('create-invite'),
          label: 'Create invite',
          icon: Icons.qr_code_2_rounded,
          isLoading: _submitting,
          onPressed: () => _submit(flat),
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  fieldKey: const ValueKey('invite-name'),
                  label: 'Visitor name',
                  hint: 'Full name',
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: AppConstants.nameMaxLength,
                  validator: (v) => Validators.personName(v, field: 'Visitor name'),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('invite-mobile'),
                  label: 'Mobile number',
                  hint: '10-digit mobile',
                  controller: _mobile,
                  prefixText: '${AppConstants.countryCode}  ',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                  ],
                  validator: Validators.mobile,
                ),
                Gaps.lg,
                const FieldLabel('Visitor type'),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [
                    for (final type in reference.visitorTypes)
                      ChipOption(value: type.code, label: type.label, icon: visitorTypeIcon(type.code)),
                  ],
                  selected: _type,
                  onSelected: (value) => setState(() => _type = value),
                ),
                if (resident.flats.length > 1) ...[
                  Gaps.lg,
                  const FieldLabel('Flat'),
                  ChoiceChipBar<FlatRef>(
                    wrap: true,
                    options: [for (final f in resident.flats) ChipOption(value: f, label: f.label)],
                    selected: flat,
                    onSelected: (value) => setState(() => _flat = value),
                  ),
                ],
                Gaps.lg,
                AppTextField(
                  label: 'Purpose of visit',
                  hint: 'e.g. Dinner, Birthday party',
                  controller: _purpose,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.purposeMaxLength,
                ),
                Gaps.sm,
                const FieldLabel('When'),
                ChoiceChipBar<_Day>(
                  wrap: true,
                  options: [
                    const ChipOption(value: _Day.today, label: 'Today'),
                    const ChipOption(value: _Day.tomorrow, label: 'Tomorrow'),
                    ChipOption(
                      value: _Day.custom,
                      label: _customDate == null ? 'Pick a date' : Formatters.weekdayDate(_customDate!),
                      icon: Icons.calendar_month_outlined,
                    ),
                  ],
                  selected: _day,
                  onSelected: (value) {
                    if (value == _Day.custom) {
                      _pickDate();
                    } else {
                      setState(() {
                        _day = value;
                        _windowError = null;
                      });
                    }
                  },
                ),
                Gaps.sm,
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Valid all day'),
                  subtitle: Text(
                    'Code works ${Formatters.smartDateTime(from)} – ${Formatters.smartDateTime(until)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: _allDay,
                  onChanged: (value) => setState(() {
                    _allDay = value;
                    _windowError = null;
                  }),
                ),
                if (!_allDay)
                  Row(
                    children: [
                      Expanded(
                        child: PickerTile(
                          label: 'From',
                          icon: Icons.schedule_rounded,
                          value: _from.format(context),
                          onTap: () => _pickTime(start: true),
                        ),
                      ),
                      Gaps.hMd,
                      Expanded(
                        child: PickerTile(
                          label: 'Until',
                          icon: Icons.schedule_rounded,
                          value: _to.format(context),
                          onTap: () => _pickTime(start: false),
                        ),
                      ),
                    ],
                  ),
                if (_windowError != null) ...[
                  Gaps.sm,
                  Text(
                    _windowError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error),
                  ),
                ],
                Gaps.lg,
                Row(
                  children: [
                    Expanded(child: Text('Number of guests', style: Theme.of(context).textTheme.titleSmall)),
                    IconButton.outlined(
                      tooltip: 'Fewer guests',
                      onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    SizedBox(
                      width: AppSizes.minTouchTarget,
                      child: Text('$_guests', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    IconButton.outlined(
                      tooltip: 'More guests',
                      onPressed: _guests < AppConstants.maxGuestsPerInvite ? () => setState(() => _guests++) : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                Gaps.lg,
                AppTextField(
                  label: 'Vehicle number (optional)',
                  hint: 'e.g. MH12 AB 1234',
                  controller: _vehicle,
                  textCapitalization: TextCapitalization.characters,
                  validator: Validators.optionalVehicleNumber,
                ),
                Gaps.md,
                Text(
                  'Invites are valid for up to ${Formatters.duration(reference.maxInviteValidity)} as set by your society.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
