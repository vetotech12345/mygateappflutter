import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../application/event_providers.dart';
import '../../domain/society_event.dart';
import '../event_ui.dart';

/// Plans a society event. Everyone in the society is notified.
class NewEventScreen extends ConsumerStatefulWidget {
  const NewEventScreen({super.key});

  @override
  ConsumerState<NewEventScreen> createState() => _NewEventScreenState();
}

class _NewEventScreenState extends ConsumerState<NewEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _venue = TextEditingController();
  final _description = TextEditingController();
  EventCategory _category = EventCategory.festival;
  late DateTime _date;
  TimeOfDay _start = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 20, minute: 0);
  String? _timeError;
  Map<String, String> _fieldErrors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _date = Formatters.startOfDay(DateTime.now()).add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    _description.dispose();
    super.dispose();
  }

  DateTime get _startsAt => _date.add(Duration(hours: _start.hour, minutes: _start.minute));
  DateTime get _endsAt => _date.add(Duration(hours: _end.hour, minutes: _end.minute));

  Future<void> _pickDate() async {
    final today = Formatters.startOfDay(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: today,
      lastDate: today.add(eventMaxAdvance),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool start}) async {
    final picked = await showTimePicker(context: context, initialTime: start ? _start : _end);
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = picked;
      } else {
        _end = picked;
      }
      _timeError = null;
    });
  }

  Future<void> _create() async {
    setState(() {
      _fieldErrors = const {};
      _timeError = !_startsAt.isAfter(DateTime.now())
          ? 'Pick a start time in the future'
          : (!_endsAt.isAfter(_startsAt) ? 'The end must be after the start' : null);
    });
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _timeError != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final event = await ref.read(eventActionsProvider).create(NewSocietyEvent(
            title: _title.text,
            category: _category,
            venue: _venue.text,
            startsAt: _startsAt,
            endsAt: _endsAt,
            description: _description.text,
          ));
      if (!mounted) return;
      context.showMessage('Event created. Residents have been notified.');
      context.pushReplacement(AppRoutes.residentEvent(event.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() {
          _fieldErrors = exception.fieldErrors;
          _timeError = exception.fieldErrors['startsAt'] ?? exception.fieldErrors['endsAt'];
        });
      } else {
        context.showError(exception);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validateLength(String? value, {required String field, required int min, required int max}) {
    final text = value?.trim() ?? '';
    if (text.length < min) return '$field needs at least $min characters';
    if (text.length > max) return '$field must be under $max characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New event')),
      body: Form(
        key: _formKey,
        child: FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('create-event'),
            label: 'Create event',
            icon: Icons.event_available_outlined,
            isLoading: _saving,
            onPressed: _create,
          ),
          children: [
            AppTextField(
              fieldKey: const ValueKey('event-title'),
              label: 'Title',
              hint: 'e.g. Christmas carol evening',
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              maxLength: eventTitleMaxLength,
              errorText: _fieldErrors['title'],
              validator: (v) => _validateLength(v, field: 'Title', min: eventTitleMinLength, max: eventTitleMaxLength),
            ),
            Gaps.sm,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Type'),
                ChoiceChipBar<EventCategory>(
                  wrap: true,
                  options: [
                    for (final category in EventCategory.values) ChipOption(value: category, label: category.label, icon: category.icon),
                  ],
                  selected: _category,
                  onSelected: (category) => setState(() => _category = category),
                ),
              ],
            ),
            Gaps.lg,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PickerTile(
                  label: 'Date',
                  icon: Icons.calendar_month_outlined,
                  value: Formatters.weekdayDate(_date),
                  onTap: _pickDate,
                ),
                Gaps.sm,
                Row(
                  children: [
                    Expanded(
                      child: PickerTile(label: 'Starts', icon: Icons.schedule_rounded, value: _start.format(context), onTap: () => _pickTime(start: true)),
                    ),
                    Gaps.hMd,
                    Expanded(
                      child: PickerTile(label: 'Ends', icon: Icons.schedule_rounded, value: _end.format(context), onTap: () => _pickTime(start: false)),
                    ),
                  ],
                ),
                if (_timeError != null) ...[
                  Gaps.xs,
                  Text(_timeError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                ],
              ],
            ),
            Gaps.lg,
            AppTextField(
              fieldKey: const ValueKey('event-venue'),
              label: 'Where',
              hint: 'e.g. Clubhouse lawn',
              controller: _venue,
              textCapitalization: TextCapitalization.sentences,
              maxLength: eventVenueMaxLength,
              errorText: _fieldErrors['venue'],
              validator: (v) => _validateLength(v, field: 'Venue', min: 2, max: eventVenueMaxLength),
            ),
            Gaps.sm,
            AppTextField(
              fieldKey: const ValueKey('event-description'),
              label: 'Details (optional)',
              hint: 'What is planned, what to bring, who it is for',
              controller: _description,
              maxLines: 4,
              maxLength: eventDescriptionMaxLength,
              textCapitalization: TextCapitalization.sentences,
              errorText: _fieldErrors['description'],
            ),
          ],
        ),
      ),
    );
  }
}
