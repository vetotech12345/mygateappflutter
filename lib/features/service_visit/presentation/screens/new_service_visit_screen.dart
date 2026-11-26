import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../visitors/application/visitor_providers.dart';
import '../../../visitors/domain/visitor_repository.dart';
import '../../domain/service_category.dart';

/// Pre-approves a one-time service provider. Creates a visitor invite of
/// type `SERVICE`; the provider shows the invite code at the gate.
class NewServiceVisitScreen extends ConsumerStatefulWidget {
  const NewServiceVisitScreen({super.key});

  @override
  ConsumerState<NewServiceVisitScreen> createState() => _NewServiceVisitScreenState();
}

enum _Day { today, tomorrow }

IconData serviceCategoryIcon(ServiceCategory category) => switch (category) {
      ServiceCategory.plumber => Icons.plumbing_rounded,
      ServiceCategory.electrician => Icons.electrical_services_rounded,
      ServiceCategory.carpenter => Icons.carpenter_rounded,
      ServiceCategory.appliance => Icons.ac_unit_rounded,
      ServiceCategory.pestControl => Icons.pest_control_rounded,
      ServiceCategory.painter => Icons.format_paint_outlined,
      ServiceCategory.internet => Icons.router_outlined,
      ServiceCategory.cleaning => Icons.cleaning_services_outlined,
      ServiceCategory.other => Icons.handyman_outlined,
    };

class _NewServiceVisitScreenState extends ConsumerState<NewServiceVisitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _company = TextEditingController();
  final _vehicle = TextEditingController();
  ServiceCategory? _category;
  _Day _day = _Day.today;
  late TimeOfDay _from;
  late TimeOfDay _until;
  String? _categoryError;
  String? _windowError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // From the next 5 minutes, for three hours (not past midnight).
    final now = DateTime.now();
    final start = now.add(Duration(minutes: 5 - now.minute % 5));
    if (!Formatters.isSameDay(start, now)) _day = _Day.tomorrow;
    _from = TimeOfDay.fromDateTime(start);
    final end = start.add(const Duration(hours: 3));
    _until = Formatters.isSameDay(start, end) ? TimeOfDay.fromDateTime(end) : const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _company.dispose();
    _vehicle.dispose();
    super.dispose();
  }

  (DateTime, DateTime) get _window {
    final today = Formatters.startOfDay(DateTime.now());
    final date = _day == _Day.today ? today : today.add(const Duration(days: 1));
    return (
      date.add(Duration(hours: _from.hour, minutes: _from.minute)),
      date.add(Duration(hours: _until.hour, minutes: _until.minute)),
    );
  }

  String? _validateWindow(Duration maxValidity) {
    final (from, until) = _window;
    if (!until.isAfter(from)) return 'The end time must be after the start time.';
    if (!until.isAfter(DateTime.now())) return 'This time window has already passed.';
    if (until.difference(from) > maxValidity) return 'A visit can be valid for at most ${Formatters.duration(maxValidity)}.';
    return null;
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(context: context, initialTime: start ? _from : _until);
    if (picked == null) return;
    setState(() {
      if (start) {
        _from = picked;
      } else {
        _until = picked;
      }
      _windowError = null;
    });
  }

  Future<void> _book() async {
    final maxValidity = ref.read(referenceDataOrDefaultsProvider).maxInviteValidity;
    setState(() {
      _categoryError = _category == null ? 'Choose the kind of service' : null;
      _windowError = _validateWindow(maxValidity);
    });
    final formValid = _formKey.currentState?.validate() ?? false;
    final flat = ref.read(currentUserProvider)?.resident?.primaryFlat;
    if (!formValid || _categoryError != null || _windowError != null || flat == null) return;
    FocusScope.of(context).unfocus();

    final (from, until) = _window;
    final vehicle = _vehicle.text.trim().toUpperCase();
    setState(() => _saving = true);
    try {
      final visitor = await ref.read(visitorActionsProvider).invite(VisitorInvite(
            name: _name.text.trim(),
            mobile: Validators.normalizeMobile(_mobile.text),
            typeCode: serviceVisitorType,
            flatId: flat.id,
            purpose: _category!.purposeWith(_company.text),
            validFrom: from,
            validUntil: until,
            vehicleNumber: vehicle.isEmpty ? null : vehicle,
          ));
      if (!mounted) return;
      context.showMessage('Visit booked. Share code ${visitor.passCode} with ${Formatters.firstName(visitor.name)}.');
      context.pushReplacement(AppRoutes.residentVisitor(visitor.id));
    } catch (error) {
      if (mounted) context.showError(AppException.from(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(currentUserProvider)?.resident == null) return const Scaffold(body: LoadingView());
    final theme = Theme.of(context);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error);

    return Scaffold(
      appBar: AppBar(title: const Text('Book a service visit')),
      body: Form(
        key: _formKey,
        child: FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('book-service-visit'),
            label: 'Book visit',
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _book,
          ),
          // One list item per section, so errors never shift the text fields.
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('What service?'),
                ChoiceChipBar<ServiceCategory>(
                  wrap: true,
                  options: [
                    for (final category in ServiceCategory.values)
                      ChipOption(value: category, label: category.label, icon: serviceCategoryIcon(category)),
                  ],
                  selected: _category,
                  onSelected: (category) => setState(() {
                    _category = category;
                    _categoryError = null;
                  }),
                ),
                if (_categoryError != null) ...[Gaps.xs, Text(_categoryError!, style: errorStyle)],
              ],
            ),
            Gaps.lg,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  fieldKey: const ValueKey('service-name'),
                  label: 'Name of the person coming',
                  hint: 'Full name',
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.nameMaxLength,
                  validator: Validators.personName,
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('service-mobile'),
                  label: 'Their mobile',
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
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('service-company'),
                  label: 'Company (optional)',
                  hint: 'e.g. UrbanFix',
                  controller: _company,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('service-vehicle'),
                  label: 'Vehicle number (optional)',
                  hint: 'e.g. MH12 AB 1234',
                  controller: _vehicle,
                  textCapitalization: TextCapitalization.characters,
                  validator: Validators.optionalVehicleNumber,
                ),
              ],
            ),
            Gaps.lg,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('When?'),
                ChoiceChipBar<_Day>(
                  wrap: true,
                  options: const [
                    ChipOption(value: _Day.today, label: 'Today'),
                    ChipOption(value: _Day.tomorrow, label: 'Tomorrow'),
                  ],
                  selected: _day,
                  onSelected: (day) => setState(() {
                    _day = day;
                    _windowError = null;
                  }),
                ),
                Gaps.sm,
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
                        value: _until.format(context),
                        onTap: () => _pickTime(start: false),
                      ),
                    ),
                  ],
                ),
                Gaps.xs,
                Text(
                  _windowError ?? 'Security lets them in with the code during this time and records when they leave.',
                  style: _windowError != null ? errorStyle : theme.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
