import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../application/poll_providers.dart';
import '../../domain/poll.dart';

/// Starts a poll for the whole society.
class NewPollScreen extends ConsumerStatefulWidget {
  const NewPollScreen({super.key});

  @override
  ConsumerState<NewPollScreen> createState() => _NewPollScreenState();
}

/// One answer line, keyed by [id] so removing a line keeps the others intact.
class _OptionRow {
  _OptionRow(this.id);

  final int id;
  final text = TextEditingController();
}

class _NewPollScreenState extends ConsumerState<NewPollScreen> {
  final _question = TextEditingController();
  final _rows = <_OptionRow>[];
  int _nextId = 0;
  Duration _runFor = const Duration(days: 3);
  String? _questionError;
  String? _optionsError;
  bool _saving = false;

  static const _durations = [
    (Duration(days: 1), '1 day'),
    (Duration(days: 3), '3 days'),
    (Duration(days: 7), '1 week'),
    (Duration(days: 14), '2 weeks'),
  ];

  @override
  void initState() {
    super.initState();
    _rows
      ..add(_OptionRow(_nextId++))
      ..add(_OptionRow(_nextId++));
  }

  @override
  void dispose() {
    _question.dispose();
    for (final row in _rows) {
      row.text.dispose();
    }
    super.dispose();
  }

  void _removeRow(_OptionRow row) {
    setState(() => _rows.remove(row));
    row.text.dispose();
  }

  String? _validate() {
    final options = _rows.map((r) => r.text.text.trim()).where((t) => t.isNotEmpty).toList();
    if (options.length < pollMinOptions) return 'Give at least $pollMinOptions options';
    if (options.map((o) => o.toLowerCase()).toSet().length != options.length) return 'Each option must be different';
    return null;
  }

  Future<void> _create() async {
    final question = _question.text.trim();
    setState(() {
      _questionError = question.length < pollQuestionMinLength ? 'Write a question of at least $pollQuestionMinLength characters' : null;
      _optionsError = _validate();
    });
    if (_questionError != null || _optionsError != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final poll = await ref.read(pollActionsProvider).create(NewPoll(
            question: question,
            options: [for (final row in _rows) row.text.text],
            closesAt: DateTime.now().add(_runFor),
          ));
      if (!mounted) return;
      context.showMessage('Poll started. Residents have been notified.');
      context.pushReplacement(AppRoutes.residentPoll(poll.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() {
          _questionError = exception.fieldErrors['question'];
          _optionsError = exception.fieldErrors['options'] ?? exception.fieldErrors['closesAt'];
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

    return Scaffold(
      appBar: AppBar(title: const Text('New poll')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('create-poll'),
          label: 'Start poll',
          icon: Icons.how_to_vote_outlined,
          isLoading: _saving,
          onPressed: _create,
        ),
        children: [
          AppTextField(
            fieldKey: const ValueKey('poll-question'),
            label: 'Question',
            hint: 'e.g. Should we start a weekly farmers\' market?',
            controller: _question,
            maxLines: 3,
            maxLength: pollQuestionMaxLength,
            textCapitalization: TextCapitalization.sentences,
            errorText: _questionError,
          ),
          Gaps.sm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Options'),
              for (final (i, row) in _rows.indexed)
                Padding(
                  key: ValueKey('option-row-${row.id}'),
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: ValueKey('poll-option-${row.id}'),
                          controller: row.text,
                          maxLength: pollOptionMaxLength,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) {
                            if (_optionsError != null) setState(() => _optionsError = null);
                          },
                          decoration: InputDecoration(hintText: 'Option ${i + 1}', counterText: ''),
                        ),
                      ),
                      if (_rows.length > pollMinOptions)
                        IconButton(tooltip: 'Remove option', onPressed: () => _removeRow(row), icon: const Icon(Icons.close_rounded)),
                    ],
                  ),
                ),
              if (_optionsError != null) Text(_optionsError!, style: errorStyle),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('add-poll-option'),
                  onPressed: _rows.length >= pollMaxOptions ? null : () => setState(() => _rows.add(_OptionRow(_nextId++))),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add option (up to $pollMaxOptions)'),
                ),
              ),
            ],
          ),
          Gaps.md,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FieldLabel('Voting stays open for'),
              ChoiceChipBar<Duration>(
                wrap: true,
                options: [for (final (duration, label) in _durations) ChipOption(value: duration, label: label)],
                selected: _runFor,
                onSelected: (duration) => setState(() => _runFor = duration),
              ),
              Gaps.sm,
              Text('Everyone in the society can vote once and change their vote until it closes.', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
