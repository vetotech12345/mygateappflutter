import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/l10n/l10n.dart';

Set<String> _keys(String path) {
  final json = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('every English string has a Hindi translation and vice versa', () {
    final en = _keys('lib/l10n/app_en.arb');
    final hi = _keys('lib/l10n/app_hi.arb');
    expect(en.difference(hi), isEmpty, reason: 'missing in app_hi.arb');
    expect(hi.difference(en), isEmpty, reason: 'only in app_hi.arb');
  });

  test("the app's own error messages are translated; server messages are kept", () {
    final hi = lookupAppLocalizations(const Locale('hi'));
    expect(const NetworkException().localizedMessage(hi), hi.errorMsgOffline);
    expect(const RequestTimeoutException().localizedMessage(hi), hi.errorMsgTimeout);
    expect(const ValidationException().localizedMessage(hi), hi.errorMsgValidation);
    expect(const ConflictException('This visitor was already approved.').localizedMessage(hi),
        'This visitor was already approved.');
    expect(const NetworkException().localizedMessage(englishStrings), const NetworkException().message);
  });
}
