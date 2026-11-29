import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/storage/storage_providers.dart';

/// App language chosen in Settings. `null` follows the phone's language
/// (a Hindi phone gets Hindi, everything else English).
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
