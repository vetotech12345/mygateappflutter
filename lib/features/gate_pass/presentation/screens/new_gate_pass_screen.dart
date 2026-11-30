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
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/gate_pass_providers.dart';
import '../../domain/gate_pass.dart';
import '../gate_pass_ui.dart';

/// Resident creates a gate pass: why, what, who carries it and when.
class NewGatePassScreen extends ConsumerStatefulWidget {
  const NewGatePassScreen({super.key});

  @override
  ConsumerState<NewGatePassScreen> createState() => _NewGatePassScreenState();
}

enum _Day { today, tomorrow }

/// One editable item line. The id keeps its text field attached to the
/// right line when lines above it are removed.
class _ItemRow {
  _ItemRow(this.id);

  final int id;
  final name = TextEditingController();
  int quantity = 1;
}

class _NewGatePassScreenState extends ConsumerState<NewGatePassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carrier = TextEditingController();
  final _mobile = TextEditingController();
  final _vehicle = TextEditingController();
  final _rows = <_ItemRow>[];
  int _nextRowId = 0;
  GatePassPurpose _purpose = GatePassPurpose.shifting;
  _Day _day = _Day.today;
  late TimeOfDay _from;
  late TimeOfDay _until;
  String? _itemsError;
  String? _windowError;
  Map<String, String> _fieldErrors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _addRow();
    // From the next 5 minutes until 9 PM, or two hours when it is later.
    final now = DateTime.now();
    final start = now.add(Duration(minutes: 5 - now.minute % 5));
    if (!Formatters.isSameDay(start, now)) _day = _Day.tomorrow;
    _from = TimeOfDay.fromDateTime(start);
    final evening = DateTime(start.year, start.month, start.day, 21);
    final end = start.isBefore(evening.subtract(const Duration(hours: 1))) ? evening : start.add(const Duration(hours: 2));
    _until = Formatters.isSameDay(start, end) ? TimeOfDay.fromDateTime(end) : const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _carrier.dispose();
    _mobile.dispose();
    _vehicle.dispose();
    for (final row in _rows) {
      row.name.dispose();
    }
    super.dispose();
  }

  void _addRow() => _rows.add(_ItemRow(_nextRowId++));

  void _removeRow(_ItemRow row) {
    setState(() => _rows.remove(row));
    row.name.dispose();
  }

  (DateTime, DateTime) get _window {
    final today = Formatters.startOfDay(DateTime.now());
    final date = _day == _Day.today ? today : today.add(const Duration(days: 1));
    return (
      date.add(Duration(hours: _from.hour, minutes: _from.minute)),
      date.add(Duration(hours: _until.hour, minutes: _until.minute)),
    );
  }

  String? _validateItems() {
    final named = _rows.where((r) => r.name.text.trim().isNotEmpty).toList();
    if (named.isEmpty) return 'Add at least one item';
    if (named.any((r) => r.name.text.trim().length < 2)) return 'Item names need at least 2 characters';
    return null;
  }

  String? _validateWindow() {
    final (from, until) = _window;
    if (!until.isAfter(from)) return 'The end time must be after the start time.';
    if (!until.isAfter(DateTime.now())) return 'This time window has already passed.';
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

  Future<void> _create() async {
    setState(() {
      _itemsError = _validateItems();
      _windowError = _validateWindow();
      _fieldErrors = const {};
    });
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || _itemsError != null || _windowError != null) return;
    FocusScope.of(context).unfocus();

    final flat = ref.read(currentUserProvider)?.resident?.primaryFlat;
    if (flat == null) return;
    final (from, until) = _window;
    setState(() => _saving = true);
    try {
      final pass = await ref.read(gatePassActionsProvider).create(NewGatePass(
            flatId: flat.id,
            purpose: _purpose,
            items: [
              for (final row in _rows)
                if (row.name.text.trim().isNotEmpty) GatePassItem(name: row.name.text.trim(), quantity: row.quantity),
            ],
            carrierName: _carrier.text.trim(),
            carrierMobile: Validators.normalizeMobile(_mobile.text),
            vehicleNumber: _vehicle.text,
            validFrom: from,
            validUntil: until,
          ));
      if (!mounted) return;
      context.showMessage('Gate pass created. Share code ${pass.code} with ${pass.carrierName}.');
      context.pushReplacement(AppRoutes.residentGatePass(pass.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        final errors = exception.fieldErrors;
        setState(() {
          _itemsError = errors['items'];
          _windowError = errors['validUntil'] ?? errors['validFrom'];
          _fieldErrors = errors;
        });
      } else {
        context.showError(exception);
      }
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
      appBar: AppBar(title: const Text('New gate pass')),
      body: Form(
        key: _formKey,
        child: FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('create-gate-pass'),
            label: 'Create gate pass',
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _create,
          ),
          // One list item per section, so errors and added lines never shift
          // the fields of later sections.
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Why are the items going out?'),
                ChoiceChipBar<GatePassPurpose>(
                  wrap: true,
                  options: [
                    for (final purpose in GatePassPurpose.values)
                      ChipOption(value: purpose, label: purpose.displayLabel, icon: purpose.icon),
                  ],
                  selected: _purpose,
                  onSelected: (purpose) => setState(() => _purpose = purpose),
                ),
              ],
            ),
            Gaps.lg,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Items'),
                for (var i = 0; i < _rows.length; i++)
                  KeyedSubtree(
                    key: ValueKey('item-row-${_rows[i].id}'),
                    child: _ItemLine(
                      index: i,
                      row: _rows[i],
                      onChanged: () => setState(() => _itemsError = null),
                      onRemove: _rows.length > 1 ? () => _removeRow(_rows[i]) : null,
                    ),
                  ),
                if (_itemsError != null) Text(_itemsError!, style: errorStyle),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('add-gate-item'),
                    onPressed: _rows.length >= gatePassMaxItems ? null : () => setState(_addRow),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add another item'),
                  ),
                ),
              ],
            ),
            Gaps.md,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  fieldKey: const ValueKey('gate-carrier'),
                  label: 'Who is carrying them?',
                  hint: 'e.g. Raju (Shree Packers)',
                  controller: _carrier,
                  textCapitalization: TextCapitalization.words,
                  maxLength: AppConstants.nameMaxLength,
                  errorText: _fieldErrors['carrierName'],
                  validator: (v) => Validators.text(v, field: 'Name', min: 2, max: AppConstants.nameMaxLength),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('gate-carrier-mobile'),
                  label: 'Their mobile (optional)',
                  hint: '10-digit mobile',
                  controller: _mobile,
                  prefixText: '${AppConstants.countryCode}  ',
                  keyboardType: TextInputType.phone,
                  errorText: _fieldErrors['carrierMobile'],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                  ],
                  validator: Validators.optionalMobile,
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('gate-vehicle'),
                  label: 'Vehicle number (optional)',
                  hint: 'e.g. MH12 AB 1234',
                  controller: _vehicle,
                  textCapitalization: TextCapitalization.characters,
                  errorText: _fieldErrors['vehicleNumber'],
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
                  _windowError ?? 'The pass works once: security checks the items and lets them out a single time.',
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

class _ItemLine extends StatelessWidget {
  const _ItemLine({required this.index, required this.row, required this.onChanged, this.onRemove});

  final int index;
  final _ItemRow row;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StatefulBuilder(
      builder: (context, setLocal) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: ValueKey('gate-item-name-${row.id}'),
                controller: row.name,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 60,
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(hintText: index == 0 ? 'e.g. Carton box' : 'Item', counterText: ''),
              ),
            ),
            Gaps.hSm,
            IconButton(
              tooltip: 'Fewer',
              onPressed: row.quantity > 1 ? () => setLocal(() => row.quantity--) : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            SizedBox(
              width: AppSpacing.xxl,
              child: Text(
                '${row.quantity}',
                key: ValueKey('gate-item-qty-${row.id}'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: ValueKey('gate-item-more-${row.id}'),
              tooltip: 'More',
              onPressed: row.quantity < gatePassMaxQuantity ? () => setLocal(() => row.quantity++) : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
            if (onRemove != null)
              IconButton(tooltip: 'Remove item', onPressed: onRemove, icon: const Icon(Icons.close_rounded)),
          ],
        ),
      ),
    );
  }
}
