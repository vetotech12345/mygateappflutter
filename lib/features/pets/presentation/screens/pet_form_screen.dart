import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/picker_tile.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/pet_providers.dart';
import '../../domain/pet.dart';
import '../pet_ui.dart';

/// Adds a pet, or edits one when [petId] is given.
class PetFormScreen extends ConsumerWidget {
  const PetFormScreen({super.key, this.petId});

  final String? petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flat = ref.watch(currentUserProvider)?.resident?.primaryFlat;
    if (flat == null) return const Scaffold(body: LoadingView());
    final id = petId;
    if (id == null) return _PetForm(flatId: flat.id);
    return AsyncValueView<List<Pet>>(
      value: ref.watch(myPetsProvider),
      onRetry: () => ref.invalidate(myPetsProvider),
      loading: const Scaffold(body: LoadingView()),
      data: (pets) {
        final pet = pets.where((p) => p.id == id).firstOrNull;
        if (pet == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(icon: Icons.pets_outlined, title: 'Pet not found', message: 'This pet was removed.'),
          );
        }
        return _PetForm(key: ValueKey(pet.id), flatId: flat.id, pet: pet);
      },
    );
  }
}

class _PetForm extends ConsumerStatefulWidget {
  const _PetForm({super.key, required this.flatId, this.pet});

  final String flatId;
  final Pet? pet;

  @override
  ConsumerState<_PetForm> createState() => _PetFormState();
}

class _PetFormState extends ConsumerState<_PetForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _notes;
  late PetSpecies _species;
  DateTime? _vaccinatedUntil;
  Map<String, String> _fieldErrors = const {};
  bool _saving = false;

  bool get _isEditing => widget.pet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.pet;
    _name = TextEditingController(text: pet?.name ?? '');
    _breed = TextEditingController(text: pet?.breed ?? '');
    _notes = TextEditingController(text: pet?.notes ?? '');
    _species = pet?.species ?? PetSpecies.dog;
    _vaccinatedUntil = pet?.vaccinatedUntil;
  }

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = Formatters.startOfDay(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _vaccinatedUntil ?? today.add(const Duration(days: 365)),
      firstDate: today.subtract(const Duration(days: 3 * 365)),
      lastDate: today.add(const Duration(days: 3 * 365)),
      helpText: 'Vaccination valid until',
    );
    if (picked != null) setState(() => _vaccinatedUntil = picked);
  }

  Future<void> _save() async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final draft = PetDraft(
      name: _name.text,
      species: _species,
      breed: _breed.text,
      vaccinatedUntil: _vaccinatedUntil,
      notes: _notes.text,
    );
    setState(() => _saving = true);
    try {
      final actions = ref.read(petActionsProvider);
      final pet = _isEditing ? await actions.update(widget.flatId, widget.pet!.id, draft) : await actions.add(widget.flatId, draft);
      if (!mounted) return;
      context.showMessage(_isEditing ? 'Changes saved.' : '${pet.name} added to your flat.');
      context.pop();
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _fieldErrors = exception.fieldErrors);
      } else {
        context.showError(exception);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove() async {
    final pet = widget.pet!;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remove ${pet.name}?',
      message: '${pet.name} will no longer be listed for your flat.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(petActionsProvider).remove(widget.flatId, pet.id);
      if (!mounted) return;
      context.showMessage('${pet.name} removed.');
      context.pop();
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final until = _vaccinatedUntil;
    final preview = Pet(id: '', name: '', species: _species, vaccinatedUntil: until);
    final (vaccinationLabel, _) = preview.vaccinationLabelAt(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit pet' : 'Add pet'),
        actions: [
          if (_isEditing)
            IconButton(
              key: const ValueKey('remove-pet'),
              tooltip: 'Remove pet',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _saving ? null : _remove,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('save-pet'),
            label: _isEditing ? 'Save changes' : 'Add pet',
            isLoading: _saving,
            onPressed: _save,
          ),
          children: [
            AppTextField(
              fieldKey: const ValueKey('pet-name'),
              label: 'Name',
              hint: 'e.g. Bruno',
              controller: _name,
              textCapitalization: TextCapitalization.words,
              maxLength: 30,
              errorText: _fieldErrors['name'],
              validator: (v) => Validators.text(v, field: 'Name', max: 30),
            ),
            Gaps.sm,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Type'),
                ChoiceChipBar<PetSpecies>(
                  wrap: true,
                  options: [
                    for (final species in PetSpecies.values) ChipOption(value: species, label: species.label, icon: species.icon),
                  ],
                  selected: _species,
                  onSelected: (species) => setState(() => _species = species),
                ),
              ],
            ),
            Gaps.lg,
            AppTextField(
              fieldKey: const ValueKey('pet-breed'),
              label: 'Breed (optional)',
              hint: 'e.g. Labrador, Indie, Persian',
              controller: _breed,
              textCapitalization: TextCapitalization.words,
              maxLength: 40,
              errorText: _fieldErrors['breed'],
            ),
            Gaps.sm,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PickerTile(
                  key: const ValueKey('pet-vaccination'),
                  label: 'Anti-rabies vaccination valid until (optional)',
                  icon: Icons.vaccines_outlined,
                  value: until == null ? 'Not added' : Formatters.date(until),
                  errorText: _fieldErrors['vaccinatedUntil'],
                  onTap: _pickDate,
                ),
                Row(
                  children: [
                    Expanded(child: Text(vaccinationLabel, style: theme.textTheme.bodySmall)),
                    if (until != null)
                      TextButton(onPressed: () => setState(() => _vaccinatedUntil = null), child: const Text('Clear')),
                  ],
                ),
              ],
            ),
            Gaps.sm,
            AppTextField(
              fieldKey: const ValueKey('pet-notes'),
              label: 'Notes for security (optional)',
              hint: 'e.g. Friendly, wears a red collar',
              controller: _notes,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              maxLength: 200,
              errorText: _fieldErrors['notes'],
            ),
          ],
        ),
      ),
    );
  }
}
