import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../society/application/society_providers.dart';
import '../../application/help_providers.dart';
import '../../domain/help_content.dart';

/// Answers to common questions, the society office's contacts and app
/// feedback.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  String _query = '';

  Future<void> _sendFeedback() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FeedbackSheet(),
    );
    if ((sent ?? false) && mounted) context.showMessage('Thanks! Your feedback was sent to the SafeGate team.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final society = ref.watch(mySocietyProvider).value;
    final query = _query.trim().toLowerCase();
    final topics = [
      for (final (title, questions) in helpTopics)
        (
          title,
          questions
              .where((q) => query.isEmpty || q.$1.toLowerCase().contains(query) || q.$2.toLowerCase().contains(query))
              .toList(),
        ),
    ].where((t) => t.$2.isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            AppSearchField(
              hint: 'Search help',
              debounce: Duration.zero,
              onChanged: (value) => setState(() => _query = value),
            ),
            Gaps.xl,
            if (topics.isEmpty)
              EmptyState(
                compact: true,
                icon: Icons.help_outline_rounded,
                title: 'No answers for "${_query.trim()}"',
                message: 'Try another word, or contact the society office below.',
              ),
            for (final (title, questions) in topics) ...[
              SectionHeader(title: title),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, (question, answer)) in questions.indexed) ...[
                      if (i > 0) const Divider(height: AppSpacing.xs),
                      ExpansionTile(
                        key: ValueKey('faq-$question'),
                        title: Text(question, style: theme.textTheme.titleSmall),
                        childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                        expandedAlignment: Alignment.centerLeft,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        children: [Text(answer, style: theme.textTheme.bodyMedium)],
                      ),
                    ],
                  ],
                ),
              ),
              Gaps.xl,
            ],
            const SectionHeader(title: 'Still need help?'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.call_outlined),
                    title: const Text('Call the society office'),
                    subtitle: Text(society?.contactPhone ?? 'Number not published', style: theme.textTheme.bodySmall),
                    enabled: society?.contactPhone != null,
                    onTap: () => callNumber(context, society!.contactPhone!.replaceAll(' ', '')),
                  ),
                  const Divider(height: AppSpacing.xs),
                  ListTile(
                    leading: const Icon(Icons.mail_outline_rounded),
                    title: const Text('Email the society office'),
                    subtitle: Text(society?.contactEmail ?? 'Email not published', style: theme.textTheme.bodySmall),
                    enabled: society?.contactEmail != null,
                    onTap: () => openExternalUrl(context, 'mailto:${society!.contactEmail}'),
                  ),
                  if (society?.officeHours != null) ...[
                    const Divider(height: AppSpacing.xs),
                    ListTile(
                      leading: const Icon(Icons.schedule_rounded),
                      title: const Text('Office hours'),
                      subtitle: Text(society!.officeHours!, style: theme.textTheme.bodySmall),
                    ),
                  ],
                  const Divider(height: AppSpacing.xs),
                  ListTile(
                    key: const ValueKey('send-feedback'),
                    leading: const Icon(Icons.feedback_outlined),
                    title: const Text('Send feedback about the app'),
                    subtitle: Text('Ideas or problems with ${AppConstants.appName}', style: theme.textTheme.bodySmall),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _sendFeedback,
                  ),
                ],
              ),
            ),
            Gaps.lg,
            Text(
              '${AppConstants.appName} v${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            Gaps.xl,
          ],
        ),
      ),
    );
  }
}

class _FeedbackSheet extends ConsumerStatefulWidget {
  const _FeedbackSheet();

  @override
  ConsumerState<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends ConsumerState<_FeedbackSheet> {
  final _message = TextEditingController();
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.length < feedbackMinLength) {
      setState(() => _error = 'Tell us a little more (at least $feedbackMinLength characters)');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(feedbackRepositoryProvider).send(text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Send feedback', style: Theme.of(context).textTheme.titleLarge),
          Gaps.sm,
          Text(
            'This goes to the app team, not the society office. For society issues, use Complaints.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Gaps.lg,
          AppTextField(
            fieldKey: const ValueKey('feedback-message'),
            controller: _message,
            hint: 'What works, what does not, what you would like to see',
            maxLines: 5,
            maxLength: feedbackMaxLength,
            errorText: _error,
            textCapitalization: TextCapitalization.sentences,
          ),
          Gaps.md,
          AppButton(key: const ValueKey('submit-feedback'), label: 'Send', isLoading: _sending, onPressed: _send),
        ],
      ),
    );
  }
}
