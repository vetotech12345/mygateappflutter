import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/onboarding_controller.dart';

class _OnboardingPage {
  const _OnboardingPage({required this.icon, required this.title, required this.message, required this.tone, required this.chips});

  final IconData icon;
  final String title;
  final String message;
  final StatusTone tone;
  final List<(IconData, String)> chips;
}

const _pages = [
  _OnboardingPage(
    icon: Icons.how_to_reg_rounded,
    title: "Know who's at your gate",
    message: 'Approve or decline visitors in a tap, from anywhere. Invite guests in advance with a one-time code.',
    tone: StatusTone.primary,
    chips: [(Icons.check_circle_rounded, 'Approved'), (Icons.qr_code_rounded, 'Invite code')],
  ),
  _OnboardingPage(
    icon: Icons.local_shipping_rounded,
    title: 'Deliveries and daily help, sorted',
    message: 'Get notified when parcels arrive and see when your domestic staff check in and out.',
    tone: StatusTone.info,
    chips: [(Icons.inventory_2_rounded, 'Parcel at gate'), (Icons.schedule_rounded, 'Checked in 8:05 AM')],
  ),
  _OnboardingPage(
    icon: Icons.apartment_rounded,
    title: 'Your society, in one place',
    message: 'Read notices from the society office and raise complaints you can track to resolution.',
    tone: StatusTone.highlight,
    chips: [(Icons.campaign_rounded, 'New notice'), (Icons.build_circle_rounded, 'In progress')],
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => ref.read(onboardingSeenProvider.notifier).complete();

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: AppDurations.medium, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: ContentContainer(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: AnimatedOpacity(
                    opacity: isLast ? 0 : 1,
                    duration: AppDurations.fast,
                    child: TextButton(onPressed: isLast ? null : _finish, child: const Text('Skip')),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) => _OnboardingPageView(page: _pages[index]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: AppDurations.medium,
                      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      width: i == _index ? AppSpacing.xxl : AppSpacing.sm,
                      height: AppSpacing.sm,
                      decoration: BoxDecoration(
                        color: i == _index ? theme.colorScheme.primary : theme.colorScheme.outline,
                        borderRadius: AppRadius.pillAll,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxl, AppSpacing.xl, AppSpacing.xl),
                child: AppButton(
                  key: const ValueKey('onboarding-next'),
                  label: isLast ? 'Get started' : 'Next',
                  icon: isLast ? Icons.arrow_forward_rounded : null,
                  onPressed: _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = page.tone.resolve(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            height: AppSizes.illustrationHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: AppSizes.illustrationHalo,
                  height: AppSizes.illustrationHalo,
                  decoration: BoxDecoration(color: tone.background, shape: BoxShape.circle),
                ),
                Container(
                  width: AppSizes.illustrationTile,
                  height: AppSizes.illustrationTile,
                  decoration: BoxDecoration(
                    gradient: context.semanticColors.heroGradient,
                    borderRadius: AppRadius.xxlAll,
                  ),
                  child: Icon(page.icon, size: AppSizes.iconHero, color: context.semanticColors.onHero),
                ),
                Positioned(
                  top: AppSizes.illustrationInset,
                  right: 0,
                  child: _FloatingChip(icon: page.chips[0].$1, label: page.chips[0].$2),
                ),
                Positioned(
                  bottom: AppSizes.illustrationInset,
                  left: 0,
                  child: _FloatingChip(icon: page.chips[1].$1, label: page.chips[1].$2),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(page.title, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          Text(
            page.message,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.iconSm, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
