import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../family/application/family_providers.dart';
import '../../../family/domain/household_member.dart';
import '../../application/kid_pass_providers.dart';
import '../../domain/kid_exit_pass.dart';
import '../kid_pass_ui.dart';

/// Parent issues a pass for one of the flat's children.
class NewKidPassScreen extends ConsumerWidget {
  const NewKidPassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flat = ref.watch(currentUserProvider)?.resident?.primaryFlat;
    if (flat == null) return const Scaffold(body: LoadingView());
    final household = ref.watch(myHouseholdProvider);

    return AsyncValueView<Household>(
      value: household,
      onRetry: () => ref.invalidate(householdProvider(flat.id)),
      loading: const Scaffold(body: LoadingView()),
      data: (household) {
        final children = household.family.where((m) => m.isMinor).toList();
        if (children.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('New kid exit pass')),
            body: EmptyState(
              icon: Icons.child_care_outlined,
              title: 'Add your child first',
              message: 'Passes are for children under 18 in My Family. Add them there and mark them as a child.',
              actionLabel: 'Add a child',
              onAction: () => context.push(AppRoutes.residentNewFamilyMember),
            ),
          );
        }
        return _PassForm(flatId: flat.id, children: children);
      },
    );
  }
}

enum _Day { today, tomorrow }

class _PassForm extends ConsumerStatefulWidget {
  const _PassForm({required this.flatId, required this.children});

  final String flatId;
  final List<HouseholdMember> children;

  @override
  ConsumerState<_PassForm> createState() => _PassFormState();
}

class _PassFormState extends ConsumerState<_PassForm> {
  final _companion = TextEditingController();
  final _note = TextEditingController();

  /// Kept as an id: the household list is re-fetched with new objects.
  String? _childId;
  _Day _day = _Day.today;
  late TimeOfDay _from;
  late TimeOfDay _until;
  bool _withSomeone = false;
  String? _childError;
  String? _windowError;
  Map<String, String> _fieldErrors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.children.length == 1) _childId = widget.children.single.id;
    // From the next 5 minutes, for two hours (not past midnight).
    final now = DateTime.now();
    final start = now.add(Duration(minutes: 5 - now.minute % 5));
    if (!Formatters.isSameDay(start, now)) _day = _Day.tomorrow; // just before midnight
    _from = TimeOfDay.fromDateTime(start);
    final end = start.add(const Duration(hours: 2));
    _until = Formatters.isSameDay(start, end) ? TimeOfDay.fromDateTime(end) : const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _companion.dispose();
    _note.dispose();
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

  String? _validateWindow() {
    final (from, until) = _window;
    if (!until.isAfter(from)) return 'The end time must be after the start time.';
    if (!until.isAfter(DateTime.now())) return 'This time window has already passed.';
    if (until.difference(from) > kidPassMaxWindow) return 'A pass can cover at most ${Formatters.duration(kidPassMaxWindow)}.';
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
    final companion = _withSomeone ? _companion.text.trim() : '';
    final childId = widget.children.any((c) => c.id == _childId) ? _childId : null;
    setState(() {
      _childError = childId == null ? 'Choose who is going out' : null;
      _windowError = _validateWindow();
      _fieldErrors = {if (_withSomeone && companion.isEmpty) 'companion': 'Who are they going with?'};
    });
    if (_childError != null || _windowError != null || _fieldErrors.isNotEmpty) return;
    FocusScope.of(context).unfocus();

    final (from, until) = _window;
    setState(() => _saving = true);
    try {
      final pass = await ref.read(kidPassActionsProvider).create(NewKidExitPass(
            flatId: widget.flatId,
            childMemberId: childId!,
            validFrom: from,
            validUntil: until,
            companion: _withSomeone ? companion : null,
            note: _note.text,
          ));
      if (!mounted) return;
      context.showMessage('Pass created for ${pass.firstName}: ${pass.windowLabel}.');
      context.pushReplacement(AppRoutes.residentKidPass(pass.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        final errors = exception.fieldErrors;
        setState(() {
          _childError = errors['child'];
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
    final theme = Theme.of(context);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error);
    final (from, until) = _window;

    return Scaffold(
      appBar: AppBar(title: const Text('New kid exit pass')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('create-kid-pass'),
          label: 'Create pass',
          icon: Icons.check_rounded,
          isLoading: _saving,
          onPressed: _create,
        ),
        // One list item per section, so errors never shift the text fields.
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('Who is going out?'),
              ChoiceChipBar<String>(
                wrap: true,
                options: [
                  for (final child in widget.children)
                    ChipOption(value: child.id, label: child.name, icon: Icons.child_care_outlined),
                ],
                selected: _childId,
                onSelected: (id) => setState(() {
                  _childId = id;
                  _childError = null;
                }),
              ),
              if (_childError != null) ...[Gaps.xs, Text(_childError!, style: errorStyle)],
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
                      key: const ValueKey('kid-pass-from'),
                      label: 'Can leave from',
                      icon: Icons.logout_rounded,
                      value: _from.format(context),
                      onTap: () => _pickTime(start: true),
                    ),
                  ),
                  Gaps.hMd,
                  Expanded(
                    child: PickerTile(
                      key: const ValueKey('kid-pass-until'),
                      label: 'Back by',
                      icon: Icons.login_rounded,
                      value: _until.format(context),
                      onTap: () => _pickTime(start: false),
                    ),
                  ),
                ],
              ),
              Gaps.xs,
              if (_windowError != null)
                Text(_windowError!, style: errorStyle)
              else
                Text(
                  'Security can let them out from ${Formatters.time(from.subtract(kidPassEarlyExitGrace))} '
                  'and expects them back by ${Formatters.time(until)}.',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          Gaps.lg,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Going'),
              ChoiceChipBar<bool>(
                wrap: true,
                options: const [
                  ChipOption(value: false, label: 'Alone', icon: Icons.person_outline_rounded),
                  ChipOption(value: true, label: 'With someone', icon: Icons.people_outline_rounded),
                ],
                selected: _withSomeone,
                onSelected: (value) => setState(() => _withSomeone = value),
              ),
              if (_withSomeone) ...[
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('kid-pass-companion'),
                  hint: 'Name, e.g. Riya (classmate) or Driver Ramu',
                  controller: _companion,
                  textCapitalization: TextCapitalization.words,
                  maxLength: kidPassTextMaxLength,
                  errorText: _fieldErrors['companion'],
                ),
              ],
            ],
          ),
          Gaps.md,
          AppTextField(
            fieldKey: const ValueKey('kid-pass-note'),
            label: 'Where to? (optional)',
            hint: 'e.g. Tuition in Sector 5',
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            maxLength: kidPassTextMaxLength,
            errorText: _fieldErrors['note'],
          ),
        ],
      ),
    );
  }
}
