import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/kid_pass_providers.dart';
import '../../domain/kid_exit_pass.dart';
import '../kid_pass_ui.dart';

/// Gate list of kid exit passes: children out now, those who may leave now,
/// and passes that start later. Refreshes itself while open.
class GuardKidPassesScreen extends ConsumerStatefulWidget {
  const GuardKidPassesScreen({super.key});

  @override
  ConsumerState<GuardKidPassesScreen> createState() => _GuardKidPassesScreenState();
}

class _GuardKidPassesScreenState extends ConsumerState<GuardKidPassesScreen> {
  Timer? _poller;
  String _query = '';
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval * 2, (_) {
      if (!mounted) return;
      ref.invalidate(currentKidPassesProvider);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  Future<void> _record(KidExitPass pass, {required bool exit}) async {
    setState(() => _busy.add(pass.id));
    try {
      final actions = ref.read(kidPassActionsProvider);
      final updated = exit ? await actions.markExit(pass.id) : await actions.markReturn(pass.id);
      if (!mounted) return;
      context.showMessage(exit
          ? '${updated.firstName}\'s exit recorded. The parents are notified.'
          : '${updated.firstName} is back. The parents are notified.');
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy.remove(pass.id));
    }
  }

  bool _matches(KidExitPass pass) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    return pass.childName.toLowerCase().contains(query) ||
        pass.flat.label.toLowerCase().contains(query) ||
        pass.flat.number.contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(currentKidPassesProvider);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.kidExitTitle)),
      body: AsyncValueView<List<KidExitPass>>(
        value: value,
        onRetry: () => ref.invalidate(currentKidPassesProvider),
        data: (passes) {
          final shown = passes.where(_matches).toList();
          final out = shown.where((p) => p.status == KidPassStatus.exited).toList();
          final ready = shown.where((p) => p.canExitAt(now)).toList();
          final later = shown.where((p) => p.startsLaterThan(now)).toList();

          Widget section(String title, List<KidExitPass> items, {Widget Function(KidExitPass pass)? action}) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(title: title, subtitle: '${items.length}'),
                  for (final pass in items) ...[
                    KidPassCard(
                      pass: pass,
                      now: now,
                      showFlat: true,
                      onTap: () => context.push(AppRoutes.guardKidPass(pass.id)),
                      action: action?.call(pass),
                    ),
                    Gaps.md,
                  ],
                  Gaps.md,
                ],
              );

          return RefreshIndicator(
            onRefresh: () => ref.refresh(currentKidPassesProvider.future),
            child: ContentContainer(
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: AppSpacing.screenPadding,
                children: [
                  AppSearchField(
                    hint: context.l10n.searchChildHint,
                    debounce: Duration.zero,
                    onChanged: (query) => setState(() => _query = query),
                  ),
                  Gaps.md,
                  InlineBanner(
                    tone: StatusTone.neutral,
                    icon: Icons.child_care_outlined,
                    message: context.l10n.kidPassRule,
                  ),
                  Gaps.xl,
                  if (out.isEmpty && ready.isEmpty && later.isEmpty)
                    EmptyState(
                      compact: true,
                      icon: Icons.child_care_outlined,
                      title: _query.trim().isEmpty ? context.l10n.noKidPasses : context.l10n.noKidPassesMatch(_query.trim()),
                      message: context.l10n.kidPassesFromParents,
                    ),
                  if (out.isNotEmpty)
                    section(context.l10n.sectionOutNow, out, action: (pass) => AppButton.tonal(
                          key: ValueKey('kid-return-${pass.id}'),
                          label: context.l10n.markReturn,
                          icon: Icons.login_rounded,
                          isLoading: _busy.contains(pass.id),
                          onPressed: () => _record(pass, exit: false),
                        )),
                  if (ready.isNotEmpty)
                    section(context.l10n.sectionCanLeaveNow, ready, action: (pass) => AppButton(
                          key: ValueKey('kid-exit-${pass.id}'),
                          label: context.l10n.markExit,
                          icon: Icons.logout_rounded,
                          isLoading: _busy.contains(pass.id),
                          onPressed: () => _record(pass, exit: true),
                        )),
                  if (later.isNotEmpty) section(context.l10n.sectionLater, later),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
