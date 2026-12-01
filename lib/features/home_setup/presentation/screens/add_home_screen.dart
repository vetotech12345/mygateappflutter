import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/layout.dart';
import '../../application/home_setup_providers.dart';
import '../../domain/home_setup.dart';
import '../home_setup_widgets.dart';
import 'home_pickers.dart';

/// Add Home: country → city → society → building → flat → owner or tenant →
/// occupancy → documents (and owner details for tenants). The society office
/// approves the request from the admin panel.
class AddHomeScreen extends ConsumerStatefulWidget {
  const AddHomeScreen({super.key});

  @override
  ConsumerState<AddHomeScreen> createState() => _AddHomeScreenState();
}

class _AddHomeScreenState extends ConsumerState<AddHomeScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  Map<String, String> _fieldErrors = const {};

  AddHomeController get _form => ref.read(addHomeFormProvider.notifier);

  Future<T?> _open<T>(Widget screen) =>
      Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

  Future<void> _pickCountry() async {
    final country = await _open<String>(const SelectCountryScreen());
    if (country != null) _form.selectCountry(country);
  }

  Future<void> _pickCity() async {
    final city = await _open<String>(SelectCityScreen(country: ref.read(addHomeFormProvider).country));
    if (city != null) _form.selectCity(city);
  }

  Future<void> _pickSociety() async {
    final form = ref.read(addHomeFormProvider);
    final society = await _open<SocietyOption>(SocietySearchScreen(country: form.country, city: form.city));
    if (society != null) _form.selectSociety(society);
  }

  Future<void> _pickFlat(BuildingOption building) async {
    final flat = await _open<FlatOption>(FlatPickerScreen(building: building));
    if (flat != null) _form.selectFlat(building, flat);
  }

  Future<void> _pickRelation() async {
    final relation = await showModalBottomSheet<HomeRelation>(
      context: context,
      showDragHandle: true,
      builder: (context) => _OptionSheet<HomeRelation>(
        title: 'You are',
        options: HomeRelation.values,
        selected: ref.read(addHomeFormProvider).relation,
        labelOf: (r) => r.label,
        descriptionOf: (r) => r.description,
      ),
    );
    if (relation != null) _form.selectRelation(relation);
  }

  Future<void> _pickOccupancy(HomeRelation relation) async {
    final status = await showModalBottomSheet<HomeOccupancyStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) => _OptionSheet<HomeOccupancyStatus>(
        title: 'Occupancy Status',
        options: relation.occupancyOptions,
        selected: ref.read(addHomeFormProvider).occupancyStatus,
        labelOf: (s) => s.label,
      ),
    );
    if (status != null) _form.selectOccupancy(status);
  }

  Future<void> _addDocument() async {
    final source = await showModalBottomSheet<_DocumentSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(context).pop(_DocumentSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose a photo'),
              onTap: () => Navigator.of(context).pop(_DocumentSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Choose a PDF file'),
              onTap: () => Navigator.of(context).pop(_DocumentSource.pdf),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final HomeUpload? upload;
      if (source == _DocumentSource.pdf) {
        final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['pdf']);
        upload = file == null ? null : HomeUpload(name: file.name, bytes: await file.readAsBytes());
      } else {
        final photo = await ImagePicker().pickImage(
          source: source == _DocumentSource.camera ? ImageSource.camera : ImageSource.gallery,
          maxWidth: AppConstants.imageMaxDimension,
          maxHeight: AppConstants.imageMaxDimension,
          imageQuality: AppConstants.imageQuality,
        );
        upload = photo == null ? null : HomeUpload(name: photo.name, bytes: await photo.readAsBytes());
      }
      if (upload == null || !mounted) return;
      if (upload.bytes.length > HomeUpload.maxBytes) {
        context.showMessage('This file is larger than 5 MB. Choose a smaller file.');
        return;
      }
      _form.addDocument(upload);
    } catch (_) {
      if (mounted) context.showMessage("Couldn't open that file. Check the app's storage and camera permissions.");
    }
  }

  Future<void> _submit() async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? true)) return;
    final form = ref.read(addHomeFormProvider);
    if (!form.canSubmit) return;
    setState(() => _saving = true);
    try {
      final request = form.toRequest();
      await ref.read(homeSetupActionsProvider).request(NewHomeRequest(
            flatId: request.flatId,
            relation: request.relation,
            occupancyStatus: request.occupancyStatus,
            ownerName: request.ownerName,
            ownerMobile:
                (request.ownerMobile?.trim().isEmpty ?? true) ? null : Validators.normalizeMobile(request.ownerMobile),
            documents: request.documents,
          ));
      if (!mounted) return;
      context.showMessage('Request sent. The society office will review it.');
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.myHomes);
      }
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _fieldErrors = exception.fieldErrors);
      }
      context.showError(exception);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(addHomeFormProvider);
    final children = <Widget>[
      ChoiceBox(label: 'Country', value: form.country, hint: 'Select country', onTap: _pickCountry),
      ChoiceBox(label: 'City', value: form.city, hint: 'Select city', onTap: _pickCity),
      ChoiceBox(
        key: const ValueKey('society-field'),
        label: 'Society',
        value: form.society?.name,
        hint: 'Enter Society Name',
        searchStyle: form.society == null,
        onTap: _pickSociety,
      ),
      if (form.society != null && form.flat == null) _BuildingList(society: form.society!, onPick: _pickFlat),
      if (form.flat != null) ...[
        ChoiceBox(label: 'Building', value: form.building?.name, onTap: _form.clearBuilding),
        ChoiceBox(
          key: const ValueKey('flat-field'),
          label: 'Flat No.',
          value: form.flat!.display,
          onTap: () => _pickFlat(form.building!),
        ),
        ..._youAre(form),
        if (form.relation != null) ..._occupancy(form),
        if (form.occupancyStatus != null) ..._documents(form),
        if (form.occupancyStatus != null && form.relation == HomeRelation.tenant) ..._ownerDetails(form),
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Add Home')),
      body: form.flat == null
          ? ContentContainer(child: ListView(padding: AppSpacing.screenPadding, children: children))
          : Form(
              key: _formKey,
              child: FormScaffoldBody(
                bottom: AppButton(
                  key: const ValueKey('add-home-submit'),
                  label: 'Add Flat/Villa',
                  isLoading: _saving,
                  onPressed: form.canSubmit ? _submit : null,
                ),
                children: children,
              ),
            ),
    );
  }

  List<Widget> _youAre(AddHomeForm form) {
    final theme = Theme.of(context);
    if (form.relation != null) {
      return [
        ChoiceBox(key: const ValueKey('relation-field'), label: 'You are', value: form.relation!.label, onTap: _pickRelation),
      ];
    }
    return [
      const FieldLabel('You are'),
      Row(
        children: [
          for (final side in HomeSide.values) ...[
            if (side == HomeSide.tenant) const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _PillButton(
                key: ValueKey('side-${side.name}'),
                label: side == HomeSide.owner ? 'Owner' : 'Tenant',
                selected: form.side == side,
                onPressed: () => _form.selectSide(side),
              ),
            ),
          ],
        ],
      ),
      if (form.side == HomeSide.owner) ...[
        Gaps.md,
        RadioGroup<HomeRelation>(
          groupValue: form.relation,
          onChanged: (r) {
            if (r != null) _form.selectRelation(r);
          },
          child: Column(
            children: [
              for (final relation in HomeRelation.values.where((r) => r.isOwnerSide))
                RadioListTile<HomeRelation>(
                  key: ValueKey('relation-${relation.name}'),
                  value: relation,
                  contentPadding: EdgeInsets.zero,
                  title: Text(relation.label),
                  subtitle: Text(relation.description, style: theme.textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ],
      Gaps.lg,
    ];
  }

  List<Widget> _occupancy(AddHomeForm form) {
    final relation = form.relation!;
    if (form.occupancyStatus != null) {
      return [
        ChoiceBox(
          key: const ValueKey('occupancy-field'),
          label: 'Occupancy Status',
          value: form.occupancyStatus!.label,
          onTap: () => _pickOccupancy(relation),
        ),
      ];
    }
    return [
      const FieldLabel('Occupancy Status'),
      RadioGroup<HomeOccupancyStatus>(
        groupValue: form.occupancyStatus,
        onChanged: (s) {
          if (s != null) _form.selectOccupancy(s);
        },
        child: Column(
          children: [
            for (final status in relation.occupancyOptions)
              RadioListTile<HomeOccupancyStatus>(
                key: ValueKey('occupancy-${status.name}'),
                value: status,
                contentPadding: EdgeInsets.zero,
                title: Text(status.label),
              ),
          ],
        ),
      ),
      Gaps.lg,
    ];
  }

  List<Widget> _documents(AddHomeForm form) {
    final theme = Theme.of(context);
    return [
      Text(form.relation!.documentTitle, style: theme.textTheme.titleMedium),
      Gaps.xs,
      Text('The document/s will help the admin to quickly verify and approve the request.',
          style: theme.textTheme.bodyMedium),
      Gaps.sm,
      for (final document in form.documents)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(document.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
          title: Text(document.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            tooltip: 'Remove ${document.name}',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _form.removeDocument(document),
          ),
        ),
      if (_fieldErrors['documents'] != null)
        Text(_fieldErrors['documents']!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
      if (form.documents.length < AddHomeController.maxDocuments)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('upload-document'),
            onPressed: _addDocument,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text(
              'Upload File/ document',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ),
        ),
      Gaps.lg,
    ];
  }

  List<Widget> _ownerDetails(AddHomeForm form) {
    final theme = Theme.of(context);
    return [
      Text('Owner Details', style: theme.textTheme.titleMedium),
      Gaps.xs,
      Text('Owner details help the admin verify your request faster.', style: theme.textTheme.bodySmall),
      Gaps.md,
      AppTextField(
        fieldKey: const ValueKey('owner-name'),
        hint: "Owner's Name",
        initialValue: form.ownerName,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        maxLength: AppConstants.nameMaxLength,
        prefixIcon: Icons.person_outline_rounded,
        onChanged: _form.setOwnerName,
        validator: (v) => (v == null || v.trim().isEmpty) ? null : Validators.personName(v, field: "Owner's name"),
        errorText: _fieldErrors['ownerName'],
      ),
      Gaps.sm,
      AppTextField(
        fieldKey: const ValueKey('owner-mobile'),
        hint: "Owner's Mobile Number",
        initialValue: form.ownerMobile,
        prefixText: '${AppConstants.countryCode}  ',
        keyboardType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: AppConstants.mobileLength,
        onChanged: _form.setOwnerMobile,
        validator: Validators.optionalMobile,
        errorText: _fieldErrors['ownerMobile'],
      ),
      Gaps.lg,
    ];
  }
}

enum _DocumentSource { camera, gallery, pdf }

/// "SELECT BUILDING" and the buildings of the chosen society.
class _BuildingList extends ConsumerWidget {
  const _BuildingList({required this.society, required this.onPick});

  final SocietyOption society;
  final ValueChanged<BuildingOption> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final buildings = ref.watch(homeBuildingsProvider(society.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CapsHeader('Select Building'),
        AsyncValueView<List<BuildingOption>>(
          value: buildings,
          onRetry: () => ref.invalidate(homeBuildingsProvider(society.id)),
          data: (list) {
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('This society has no buildings on the app yet. Contact the society office.',
                    style: theme.textTheme.bodyMedium),
              );
            }
            return Column(
              children: [
                for (final building in list) ...[
                  const Divider(height: 1),
                  ListTile(
                    key: ValueKey('building-${building.id}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.apartment_outlined, color: theme.colorScheme.outline, size: AppSizes.iconLg),
                    title: Text(building.name, style: theme.textTheme.titleMedium),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onPick(building),
                  ),
                ],
                const Divider(height: 1),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Owner / Tenant buttons.
class _PillButton extends StatelessWidget {
  const _PillButton({super.key, required this.label, required this.selected, required this.onPressed});

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
        shape: const StadiumBorder(),
        foregroundColor: selected ? scheme.primary : scheme.onSurface,
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: Text(label),
    );
  }
}

/// Bottom sheet to change "You are" or the occupancy status.
class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.labelOf,
    this.descriptionOf,
    this.selected,
  });

  final String title;
  final List<T> options;
  final String Function(T) labelOf;
  final String Function(T)? descriptionOf;
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            for (final option in options)
              ListTile(
                title: Text(labelOf(option)),
                subtitle: descriptionOf == null ? null : Text(descriptionOf!(option)),
                trailing: option == selected ? Icon(Icons.check_rounded, color: theme.colorScheme.primary) : null,
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        ),
      ),
    );
  }
}
