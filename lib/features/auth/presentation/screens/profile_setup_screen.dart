import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../profile/application/profile_providers.dart';
import '../../../profile/presentation/widgets/society_info_card.dart';
import '../../application/auth_providers.dart';
import '../widgets/auth_step_header.dart';

/// First-login profile completion. Also used to edit the profile later.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  bool _saving = false;
  Map<String, String> _fieldErrors = const {};

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _name = TextEditingController(text: user?.name ?? '');
    _email = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _fieldErrors = const {});
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final email = _email.text.trim();
      await ref.read(profileControllerProvider).save(name: _name.text.trim(), email: email.isEmpty ? null : email);
      if (!mounted) return;
      if (widget.isEditing) {
        context.showMessage(context.l10n.profileUpdated);
        context.pop();
      }
      // First-time setup: the router redirects to the dashboard.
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(
        title: widget.isEditing ? Text(context.l10n.editProfile) : null,
        automaticallyImplyLeading: widget.isEditing,
        actions: [
          if (!widget.isEditing)
            TextButton(
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
              child: Text(context.l10n.logOut),
            ),
        ],
      ),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('save-profile'),
          label: widget.isEditing ? context.l10n.saveChanges : context.l10n.continueLabel,
          isLoading: _saving,
          onPressed: _save,
        ),
        children: [
          if (!widget.isEditing) ...[
            AuthStepHeader(
              icon: Icons.person_outline_rounded,
              title: context.l10n.completeProfile,
              subtitle: context.l10n.profileSetupSubtitle(Formatters.mobile(user.mobile)),
            ),
            Gaps.xxl,
          ],
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  fieldKey: const ValueKey('name-field'),
                  label: context.l10n.fullName,
                  hint: context.l10n.nameExampleHint,
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  maxLength: AppConstants.nameMaxLength,
                  validator: (v) => Validators.personName(v, field: context.l10n.fullName),
                  errorText: _fieldErrors['name'],
                ),
                Gaps.sm,
                AppTextField(
                  label: context.l10n.emailOptional,
                  hint: 'you@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.optionalEmail,
                  errorText: _fieldErrors['email'],
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
          ),
          // Someone without an approved flat adds their home next.
          if (!user.needsHome) ...[
            Gaps.xl,
            SocietyInfoCard(user: user),
            Gaps.md,
            Text(
              context.l10n.profileManagedByOffice,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
