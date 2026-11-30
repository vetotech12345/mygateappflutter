import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../../shared/widgets/flat_picker_field.dart';
import '../../application/delivery_providers.dart';
import '../../domain/delivery.dart';
import '../delivery_ui.dart';

/// Guard registers a delivery agent. Whether the resident must approve is
/// decided by the backend's category rules.
class GuardNewDeliveryScreen extends ConsumerStatefulWidget {
  const GuardNewDeliveryScreen({super.key});

  @override
  ConsumerState<GuardNewDeliveryScreen> createState() => _GuardNewDeliveryScreenState();
}

class _GuardNewDeliveryScreenState extends ConsumerState<GuardNewDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _company = TextEditingController();
  final _agent = TextEditingController();
  final _mobile = TextEditingController();
  final _notes = TextEditingController();
  String? _category;
  FlatRef? _flat;
  int _packages = 1;
  bool _submitting = false;
  String? _categoryError;

  @override
  void dispose() {
    _company.dispose();
    _agent.dispose();
    _mobile.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _categoryError = _category == null ? context.l10n.selectDeliveryType : null);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _category == null || _flat == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final mobile = Validators.normalizeMobile(_mobile.text);
      final notes = _notes.text.trim();
      final delivery = await ref.read(deliveryActionsProvider).create(NewDeliveryRequest(
            categoryCode: _category!,
            company: _company.text.trim(),
            agentName: _agent.text.trim(),
            agentMobile: mobile.isEmpty ? null : mobile,
            flatId: _flat!.id,
            packageCount: _packages,
            notes: notes.isEmpty ? null : notes,
          ));
      if (!mounted) return;
      context.showMessage(
        delivery.status == DeliveryStatus.pending
            ? context.l10n.deliverySentForApproval(delivery.flat.label)
            : context.l10n.deliveryNoApproval,
      );
      context.pushReplacement(AppRoutes.guardDelivery(delivery.id));
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reference = ref.watch(referenceDataOrDefaultsProvider);
    final selected = reference.deliveryCategories.where((c) => c.code == _category).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.deliveryEntryTitle)),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('submit-delivery'),
          label: context.l10n.registerDelivery,
          icon: Icons.local_shipping_outlined,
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
                FieldLabel(context.l10n.deliveryType),
                ChoiceChipBar<String>(
                  wrap: true,
                  large: true,
                  options: [
                    for (final c in reference.deliveryCategories)
                      ChipOption(value: c.code, label: c.label, icon: deliveryCategoryIcon(c.code)),
                  ],
                  selected: _category,
                  onSelected: (value) => setState(() {
                    _category = value;
                    _categoryError = null;
                  }),
                ),
                if (_categoryError != null) ...[
                  Gaps.xs,
                  Text(_categoryError!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
                ],
                if (selected != null) ...[
                  Gaps.md,
                  _ApprovalHint(category: selected),
                ],
                Gaps.lg,
                FieldLabel(context.l10n.company),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [for (final name in reference.deliveryCompanies) ChipOption(value: name, label: name)],
                  selected: reference.deliveryCompanies.contains(_company.text) ? _company.text : null,
                  onSelected: (value) => setState(() => _company.text = value),
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('delivery-company'),
                  hint: context.l10n.orTypeCompany,
                  controller: _company,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.text(v, field: context.l10n.company, max: AppConstants.nameMaxLength),
                  onChanged: (_) => setState(() {}),
                ),
                Gaps.md,
                AppTextField(
                  fieldKey: const ValueKey('delivery-agent'),
                  label: context.l10n.agentName,
                  hint: context.l10n.agentNameHint,
                  controller: _agent,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => Validators.personName(v, field: context.l10n.agentName),
                ),
                Gaps.md,
                AppTextField(
                  label: context.l10n.agentMobileOptional,
                  hint: '10-digit mobile',
                  controller: _mobile,
                  prefixText: '${AppConstants.countryCode}  ',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppConstants.mobileLength),
                  ],
                  validator: Validators.optionalMobile,
                ),
                Gaps.xl,
                FlatPickerField(value: _flat, onChanged: (flat) => setState(() => _flat = flat)),
                Gaps.lg,
                Row(
                  children: [
                    Expanded(child: Text(context.l10n.packages, style: Theme.of(context).textTheme.titleSmall)),
                    IconButton.outlined(
                      tooltip: context.l10n.fewerPackages,
                      onPressed: _packages > 1 ? () => setState(() => _packages--) : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    SizedBox(
                      width: AppSizes.minTouchTarget,
                      child: Text('$_packages', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                    ),
                    IconButton.outlined(
                      tooltip: context.l10n.morePackages,
                      onPressed: _packages < AppConstants.maxPackages ? () => setState(() => _packages++) : null,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                Gaps.lg,
                AppTextField(
                  label: context.l10n.notesOptional,
                  hint: 'e.g. Fragile, cash on delivery',
                  controller: _notes,
                  maxLines: 2,
                  maxLength: AppConstants.notesMaxLength,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalHint extends StatelessWidget {
  const _ApprovalHint({required this.category});

  final LookupItem category;

  @override
  Widget build(BuildContext context) {
    final needsApproval = category.requiresApproval ?? true;
    return InlineBanner(
      message: needsApproval
          ? '${category.label} deliveries need the resident to approve before entry.'
          : '${category.label} deliveries are allowed without approval. The resident is informed.',
      tone: needsApproval ? StatusTone.warning : StatusTone.success,
      icon: needsApproval ? Icons.how_to_reg_outlined : Icons.verified_outlined,
    );
  }
}
