import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/photo_picker_field.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/complaint_providers.dart';
import '../../domain/complaint.dart';
import '../complaint_widgets.dart';

class NewComplaintScreen extends ConsumerStatefulWidget {
  const NewComplaintScreen({super.key});

  @override
  ConsumerState<NewComplaintScreen> createState() => _NewComplaintScreenState();
}

class _NewComplaintScreenState extends ConsumerState<NewComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  String? _category;
  String? _imagePath;
  bool _submitting = false;
  String? _categoryError;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _categoryError = _category == null ? 'Choose a category' : null;
      _fieldErrors = const {};
    });
    final valid = _formKey.currentState?.validate() ?? false;
    final flat = ref.read(currentUserProvider)?.resident?.primaryFlat;
    if (!valid || _category == null || flat == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final complaint = await ref.read(complaintActionsProvider).create(NewComplaint(
            categoryCode: _category!,
            title: _title.text.trim(),
            description: _description.text.trim(),
            flatId: flat.id,
            imagePath: _imagePath,
          ));
      if (!mounted) return;
      context.showMessage('Complaint ${complaint.ticketNumber} raised. The society office has been notified.');
      context.pushReplacement(AppRoutes.residentComplaint(complaint.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _fieldErrors = exception.fieldErrors);
      } else {
        context.showError(exception);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(referenceDataOrDefaultsProvider).complaintCategories;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Raise a complaint')),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('submit-complaint'),
          label: 'Submit complaint',
          isLoading: _submitting,
          onPressed: _submit,
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel('Category'),
                ChoiceChipBar<String>(
                  wrap: true,
                  options: [
                    for (final c in categories) ChipOption(value: c.code, label: c.label, icon: complaintCategoryIcon(c.code)),
                  ],
                  selected: _category,
                  onSelected: (value) => setState(() {
                    _category = value;
                    _categoryError = null;
                  }),
                ),
                if (_categoryError != null) ...[
                  Gaps.xs,
                  Text(_categoryError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                ],
                Gaps.lg,
                AppTextField(
                  fieldKey: const ValueKey('complaint-title'),
                  label: 'Title',
                  hint: 'e.g. Water leakage in kitchen',
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: AppConstants.complaintTitleMaxLength,
                  validator: (v) => Validators.text(v, field: 'Title', min: 5, max: AppConstants.complaintTitleMaxLength),
                  errorText: _fieldErrors['title'],
                ),
                Gaps.sm,
                AppTextField(
                  fieldKey: const ValueKey('complaint-description'),
                  label: 'Description',
                  hint: 'What is the problem, where is it, and since when?',
                  controller: _description,
                  maxLines: 5,
                  minLines: 4,
                  maxLength: AppConstants.complaintDescriptionMaxLength,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => Validators.text(
                    v,
                    field: 'Description',
                    min: 10,
                    max: AppConstants.complaintDescriptionMaxLength,
                  ),
                  errorText: _fieldErrors['description'],
                ),
                Gaps.sm,
                PhotoPickerField(
                  label: 'Photo',
                  path: _imagePath,
                  helper: 'A photo helps the maintenance team',
                  onChanged: (path) => setState(() => _imagePath = path),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
