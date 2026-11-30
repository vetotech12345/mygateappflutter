import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/storage_providers.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/domain/app_user.dart';

/// App language chosen in Settings. `null` follows the phone's language
/// (a Hindi phone gets Hindi, everything else English). Only guards and the
/// sign-in screens use it; see [appLocaleProvider].
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.watch(appPreferencesProvider).languageCode;
    return code == null ? null : Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    await ref.read(appPreferencesProvider).setLanguageCode(locale?.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);

/// The language the app runs in. Hindi is for the guard app only, so a
/// signed-in resident always gets English, whatever Settings or the phone
/// say. The saved choice is kept: a guard signing in on the same phone gets
/// it back.
final appLocaleProvider = Provider<Locale?>((ref) {
  final role = ref.watch(currentUserProvider.select((user) => user?.role));
  if (role == UserRole.resident) return const Locale('en');
  return ref.watch(localeProvider);
});
