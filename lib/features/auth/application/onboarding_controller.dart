import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';

class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).onboardingSeen;

  Future<void> complete() async {
    await ref.read(appPreferencesProvider).setOnboardingSeen();
    state = true;
  }
}

/// Whether the onboarding carousel has been completed on this device.
final onboardingSeenProvider = NotifierProvider<OnboardingController, bool>(OnboardingController.new);
