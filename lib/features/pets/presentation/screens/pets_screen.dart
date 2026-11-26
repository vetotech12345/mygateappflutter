import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/pet_providers.dart';
import '../../domain/pet.dart';
import '../pet_ui.dart';

/// Pets registered to the resident's flat.
class PetsScreen extends ConsumerWidget {
  const PetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(myPetsProvider);
    void add() => context.push(AppRoutes.residentNewPet);

    return Scaffold(
      appBar: AppBar(title: const Text('My Pets')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-pet'),
        heroTag: 'add-pet',
        onPressed: add,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add pet'),
      ),
      body: AsyncValueView<List<Pet>>(
        value: value,
        onRetry: () => ref.invalidate(myPetsProvider),
        data: (pets) => RefreshIndicator(
          onRefresh: () => ref.refresh(myPetsProvider.future),
          child: ContentContainer(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              children: [
                const InlineBanner(
                  tone: StatusTone.info,
                  icon: Icons.pets_rounded,
                  message: 'Registered pets help security return a lost pet, and keep your vaccination record '
                      'ready for the society.',
                ),
                Gaps.xl,
                if (pets.isEmpty)
                  EmptyState(
                    compact: true,
                    icon: Icons.pets_outlined,
                    title: 'No pets added',
                    message: 'Add your dog, cat or other pet with its vaccination date.',
                    actionLabel: 'Add pet',
                    onAction: add,
                  )
                else
                  for (final pet in pets) ...[
                    _PetCard(pet: pet, onTap: () => context.push(AppRoutes.residentEditPet(pet.id))),
                    Gaps.md,
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.onTap});

  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, tone) = pet.vaccinationLabelAt(DateTime.now());
    return AppCard(
      key: ValueKey('pet-${pet.id}'),
      onTap: onTap,
      accentTone: tone == StatusTone.danger ? StatusTone.danger : null,
      child: Row(
        children: [
          ToneIcon(icon: pet.species.icon, tone: StatusTone.highlight),
          Gaps.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(pet.kind, style: theme.textTheme.bodySmall),
                if (pet.notes != null) Text(pet.notes!, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                Gaps.sm,
                StatusChip(label: label, tone: tone, icon: Icons.vaccines_outlined, dense: true),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
