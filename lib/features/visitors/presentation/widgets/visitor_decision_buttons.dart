import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';

/// Resident approve / reject actions for a pending visitor.
class VisitorDecisionButtons extends ConsumerWidget {
  const VisitorDecisionButtons({super.key, required this.visitor, this.large = false});

  final Visitor visitor;
  final bool large;

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(visitorActionsProvider).approve(visitor.id);
      if (context.mounted) context.showMessage('${visitor.name} approved. Security has been notified.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final reason = await showReasonSheet(
      context,
      title: context.l10n.rejectVisitorQuestion(visitor.name),
      confirmLabel: context.l10n.rejectVisitor,
      suggestions: [context.l10n.reasonNotExpecting, context.l10n.reasonNotAtHome, context.l10n.reasonUnknownPerson],
      maxLength: AppConstants.rejectReasonMaxLength,
    );
    if (reason == null || !context.mounted) return;
    try {
      await ref.read(visitorActionsProvider).reject(visitor.id, reason: reason.isEmpty ? null : reason);
      if (context.mounted) context.showMessage('${visitor.name} rejected. Security will not allow entry.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(visitorBusyProvider).contains(visitor.id);
    final size = large ? AppButtonSize.large : AppButtonSize.regular;
    return Row(
      children: [
        Expanded(
          child: AppButton.outlined(
            key: ValueKey('reject-${visitor.id}'),
            label: context.l10n.reject,
            icon: Icons.close_rounded,
            size: size,
            onPressed: busy ? null : () => _reject(context, ref),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppButton(
            key: ValueKey('approve-${visitor.id}'),
            label: context.l10n.approve,
            icon: Icons.check_rounded,
            size: size,
            isLoading: busy,
            onPressed: () => _approve(context, ref),
          ),
        ),
      ],
    );
  }
}

/// Guard action to record entry for an approved / pre-approved visitor.
class MarkEntryButton extends ConsumerWidget {
  const MarkEntryButton({super.key, required this.visitor, this.large = false, this.onDone});

  final Visitor visitor;
  final bool large;
  final ValueChanged<Visitor>? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(visitorBusyProvider).contains(visitor.id);
    return AppButton(
      key: ValueKey('entry-${visitor.id}'),
      label: context.l10n.markEntry,
      icon: Icons.login_rounded,
      size: large ? AppButtonSize.large : AppButtonSize.regular,
      isLoading: busy,
      onPressed: () async {
        try {
          final updated = await ref.read(visitorActionsProvider).markEntry(visitor.id);
          if (context.mounted) context.showMessage(context.l10n.entryRecordedFor(visitor.name));
          onDone?.call(updated);
        } catch (error) {
          if (context.mounted) context.showError(error);
        }
      },
    );
  }
}

/// Guard action to record exit, with confirmation. Disabled while a request
/// is in flight so the exit cannot be submitted twice.
class RecordExitButton extends ConsumerWidget {
  const RecordExitButton({super.key, required this.visitor, this.large = false});

  final Visitor visitor;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(visitorBusyProvider).contains(visitor.id);
    return AppButton.tonal(
      key: ValueKey('exit-${visitor.id}'),
      label: context.l10n.recordExit,
      icon: Icons.logout_rounded,
      size: large ? AppButtonSize.large : AppButtonSize.regular,
      isLoading: busy,
      onPressed: () async {
        final confirmed = await showConfirmDialog(
          context,
          title: context.l10n.recordExitQuestion,
          message: context.l10n.leavingNow(visitor.name, visitor.flat.label),
          confirmLabel: context.l10n.recordExit,
        );
        if (!confirmed || !context.mounted) return;
        try {
          await ref.read(visitorActionsProvider).markExit(visitor.id);
          if (context.mounted) context.showMessage(context.l10n.exitRecordedFor(visitor.name));
        } catch (error) {
          if (context.mounted) context.showError(error);
        }
      },
    );
  }
}
