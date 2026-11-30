import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../family/application/family_providers.dart';
import '../../application/emergency_alert_providers.dart';
import '../../domain/emergency_alert.dart';
import '../alert_ui.dart';

/// Resident SOS: pick what is happening, optionally add a note, confirm.
class RaiseAlertScreen extends ConsumerStatefulWidget {
  const RaiseAlertScreen({super.key});

  @override
  ConsumerState<RaiseAlertScreen> createState() => _RaiseAlertScreenState();
}

class _RaiseAlertScreenState extends ConsumerState<RaiseAlertScreen> {
  final _note = TextEditingController();
  AlertCategory? _category;
  String? _categoryError;
  String? _noteError;
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final user = ref.read(currentUserProvider);
    final flat = user?.resident?.primaryFlat;
    setState(() {
      _categoryError = _category == null ? 'Choose what is happening' : null;
      _noteError = null;
    });
    if (_category == null || flat == null) return;
    FocusScope.of(context).unfocus();

    final hasFamily = ref.read(myHouseholdProvider).value?.emergencyContacts.isNotEmpty ?? false;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Send emergency alert?',
      message: 'Security at every gate${hasFamily ? ' and your family' : ''} will be alerted right away '
          'about a ${_category!.label.toLowerCase()} emergency at ${flat.label}.',
      confirmLabel: 'Send alert',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _sending = true);
    try {
      final alert = await ref.read(alertActionsProvider).raise(NewEmergencyAlert(
            category: _category!,
            flatId: flat.id,
            note: _note.text,
          ));
      if (!mounted) return;
      context.showMessage('Alert sent. Security has been notified.');
      context.pushReplacement(AppRoutes.residentAlert(alert.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.containsKey('note')) {
        setState(() => _noteError = exception.fieldErrors['note']);
      } else {
        context.showError(exception);
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Loaded up front so the confirmation can say whether family is alerted.
    ref.watch(myHouseholdProvider);
    final flat = ref.watch(currentUserProvider)?.resident?.primaryFlat;
    final active = (ref.watch(activeAlertsProvider).value ?? const <EmergencyAlert>[])
        .where((a) => a.flat == flat)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Raise an alert')),
      body: FormScaffoldBody(
        bottom: AppButton.destructive(
          key: const ValueKey('send-alert'),
          label: 'Send emergency alert',
          icon: Icons.emergency_share_rounded,
          size: AppButtonSize.large,
          isLoading: _sending,
          onPressed: active == null ? _send : null,
        ),
        // Banners and errors live inside fixed list items, so they never
        // shift the note field below (which would reset it).
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (active != null) ...[
                InlineBanner(
                  tone: StatusTone.danger,
                  icon: Icons.emergency_share_rounded,
                  title: 'An alert from your flat is active',
                  message: '${active.category.title} · ${active.status.label}',
                  action: TextButton(
                    onPressed: () => context.pushReplacement(AppRoutes.residentAlert(active.id)),
                    child: const Text('View alert'),
                  ),
                ),
                Gaps.lg,
              ],
              Text(
                'Security at every gate is alerted instantly. Use this only for real emergencies.',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          Gaps.xl,
          SectionHeader(title: 'What is happening?', subtitle: flat == null ? null : 'Flat ${flat.label}'),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 420 ? 3 : 2;
                  final width = (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (final category in AlertCategory.values)
                        SizedBox(
                          width: width,
                          child: _CategoryTile(
                            category: category,
                            selected: _category == category,
                            onTap: () => setState(() {
                              _category = category;
                              _categoryError = null;
                            }),
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (_categoryError != null) ...[
                Gaps.sm,
                Text(_categoryError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
            ],
          ),
          Gaps.xl,
          AppTextField(
            key: const ValueKey('alert-note'),
            controller: _note,
            label: 'Details (optional)',
            hint: 'e.g. Father fainted, need help to carry him down',
            maxLines: 3,
            maxLength: alertNoteMaxLength,
            errorText: _noteError,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  final AlertCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: category.displayLabel,
      excludeSemantics: true,
      child: Material(
        key: ValueKey('alert-category-${category.name}'),
        color: selected ? scheme.errorContainer : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(
            color: selected ? scheme.error : scheme.outlineVariant,
            width: selected ? AppSizes.borderEmphasis + 0.5 : AppSizes.hairline,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.md),
            child: Column(
              children: [
                Icon(category.icon, size: AppSizes.iconLg, color: selected ? scheme.onErrorContainer : scheme.error),
                Gaps.sm,
                Text(
                  category.displayLabel,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(color: selected ? scheme.onErrorContainer : scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
