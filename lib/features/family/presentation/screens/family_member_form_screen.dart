import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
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
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/family_providers.dart';
import '../../domain/household_member.dart';

/// Adds a family member, or edits one when [memberId] is given.
class FamilyMemberFormScreen extends ConsumerWidget {
  const FamilyMemberFormScreen({super.key, this.memberId});

  final String? memberId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flat = ref.watch(currentUserProvider)?.resident?.primaryFlat;
    if (flat == null) return const Scaffold(body: LoadingView());
    final id = memberId;
    if (id == null) return _MemberForm(flatId: flat.id);

    final value = ref.watch(myHouseholdProvider);
    return AsyncValueView<Household>(
      value: value,
      onRetry: () => ref.invalidate(householdProvider(flat.id)),
      loading: const Scaffold(body: LoadingView()),
      data: (household) {
        final member = household.others.where((m) => m.id == id && m.canBeEdited).firstOrNull;
        if (member == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Member not found',
              message: 'This family member was removed or cannot be edited here.',
            ),
          );
        }
        // Keyed so the form restarts if another member is opened.
        return _MemberForm(key: ValueKey(member.id), flatId: flat.id, member: member);
      },
    );
  }
}

class _MemberForm extends ConsumerStatefulWidget {
  const _MemberForm({super.key, required this.flatId, this.member});

  final String flatId;
  final HouseholdMember? member;

  @override
  ConsumerState<_MemberForm> createState() => _MemberFormState();
}

class _MemberFormState extends ConsumerState<_MemberForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _mobile;
  FamilyRelation? _relation;
  late bool _isMinor;
  late bool _appAccess;
  String? _relationError;
  Map<String, String> _fieldErrors = const {};
  bool _saving = false;

  bool get _isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    _name = TextEditingController(text: member?.name ?? '');
    _mobile = TextEditingController(text: member?.mobile ?? '');
    _relation = member?.relation;
    _isMinor = member?.isMinor ?? false;
    _appAccess = member?.hasAppAccess ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    super.dispose();
  }

  String? _validateMobile(String? value) {
    if (_appAccess && Validators.normalizeMobile(value).isEmpty) return 'Add a mobile number to give app access';
    return Validators.optionalMobile(value);
  }

  Future<void> _save() async {
    setState(() {
      _relationError = _relation == null ? 'Choose how they are related to you' : null;
      _fieldErrors = const {};
    });
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _relation == null) return;
    FocusScope.of(context).unfocus();

    final draft = FamilyMemberDraft(
      name: _name.text.trim(),
      relation: _relation!,
      mobile: Validators.normalizeMobile(_mobile.text),
      isMinor: _isMinor,
      hasAppAccess: _appAccess,
    );
    setState(() => _saving = true);
    try {
      final actions = ref.read(familyActionsProvider);
      final saved = _isEditing
          ? await actions.update(widget.flatId, widget.member!.id, draft)
          : await actions.add(widget.flatId, draft);
      if (!mounted) return;
      final firstName = Formatters.firstName(saved.name);
      final gainedAccess = saved.hasAppAccess && !(widget.member?.hasAppAccess ?? false);
      context.showMessage(switch ((_isEditing, gainedAccess)) {
        (_, true) => '$firstName can now sign in with ${Formatters.mobile(saved.mobile!)}.',
        (true, false) => 'Changes saved.',
        (false, false) => '${saved.name} added to your family.',
      });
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
    final member = widget.member!;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remove ${member.name}?',
      message: member.hasAppAccess
          ? 'They will be signed out, lose access to the app and stop getting your flat\'s alerts.'
          : 'They will no longer be listed in your flat or get its SOS alerts.',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(familyActionsProvider).remove(widget.flatId, member.id);
      if (!mounted) return;
      context.showMessage('${member.name} removed from your family.');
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
    final losingAccess = (widget.member?.hasAppAccess ?? false) && !_appAccess;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit member' : 'Add family member'),
        actions: [
          if (_isEditing)
            IconButton(
              key: const ValueKey('remove-member'),
              tooltip: 'Remove from family',
              icon: const Icon(Icons.person_remove_outlined),
              onPressed: _saving ? null : _remove,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('save-member'),
            label: _isEditing ? 'Save changes' : 'Add member',
            isLoading: _saving,
            onPressed: _save,
          ),
          children: [
            AppTextField(
              fieldKey: const ValueKey('member-name'),
              label: 'Full name',
              hint: 'e.g. Priya Mehta',
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              maxLength: AppConstants.nameMaxLength,
              errorText: _fieldErrors['name'],
              validator: Validators.personName,
            ),
            Gaps.sm,
            // Each section is one list item whose content may grow, so showing
            // an error never shifts the fields below (which would reset them).
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Relation'),
                ChoiceChipBar<FamilyRelation>(
                  wrap: true,
                  options: [for (final relation in FamilyRelation.values) ChipOption(value: relation, label: relation.label)],
                  selected: _relation,
                  onSelected: (relation) => setState(() {
                    _relation = relation;
                    _relationError = null;
                  }),
                ),
                if (_relationError != null) ...[
                  Gaps.xs,
                  Text(_relationError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                ],
              ],
            ),
            Gaps.lg,
            SwitchListTile(
              key: const ValueKey('member-minor'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Child (under 18)'),
              subtitle: const Text('Children are on your flat\'s records but cannot sign in themselves.'),
              value: _isMinor,
              onChanged: (value) => setState(() {
                _isMinor = value;
                if (value) _appAccess = false;
              }),
            ),
            Gaps.sm,
            AppTextField(
              fieldKey: const ValueKey('member-mobile'),
              label: _appAccess ? 'Mobile number' : 'Mobile number (optional)',
              hint: '10-digit mobile',
              controller: _mobile,
              prefixText: '${AppConstants.countryCode}  ',
              keyboardType: TextInputType.phone,
              helperText: 'Used to alert them during an SOS and for app sign-in.',
              errorText: _fieldErrors['mobile'],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(AppConstants.mobileLength),
              ],
              validator: _validateMobile,
            ),
            Gaps.sm,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  key: const ValueKey('member-app-access'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('App access'),
                  subtitle: Text(
                    _isMinor
                        ? 'Not available for children.'
                        : 'They can sign in with this number to approve visitors and get alerts on their own phone.',
                  ),
                  value: _appAccess,
                  onChanged: _isMinor ? null : (value) => setState(() => _appAccess = value),
                ),
                if (_fieldErrors['appAccess'] != null)
                  Text(_fieldErrors['appAccess']!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                if (losingAccess) ...[
                  Gaps.sm,
                  const InlineBanner(
                    tone: StatusTone.warning,
                    icon: Icons.logout_rounded,
                    message: 'Turning this off signs them out of the app.',
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
