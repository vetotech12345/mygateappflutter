import 'package:flutter/widgets.dart';

import '../core/errors/app_exception.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// English strings, for code that runs outside a localized widget tree.
final AppLocalizations englishStrings = lookupAppLocalizations(const Locale('en'));

/// Strings and date locale for code that has no BuildContext: formatters,
/// validators and status labels. The app root sets them on every build (like
/// `Intl.defaultLocale`), so they follow the language chosen in Settings.
/// Outside the app (unit tests, mock server) they stay English.
abstract final class CurrentStrings {
  static AppLocalizations value = englishStrings;

  /// `intl` locale for dates and times; `null` keeps the default (English).
  static String? dateLocale;

  static void use(AppLocalizations strings, Locale locale) {
    value = strings;
    dateLocale = locale.languageCode == 'en' ? null : locale.languageCode;
  }
}

extension AppLocalizationsX on BuildContext {
  /// Strings for the current app language (English or Hindi). Falls back to
  /// English when no [AppLocalizations] delegate is installed (bare widget
  /// tests).
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations) ?? englishStrings;
}

extension LocalizedAppException on AppException {
  /// The app's own default messages in the current language. Messages that
  /// came from the server (validation, conflicts, ...) are shown as sent.
  String localizedMessage(AppLocalizations l10n) => switch (this) {
        NetworkException() when message == const NetworkException().message => l10n.errorMsgOffline,
        RequestTimeoutException() when message == const RequestTimeoutException().message => l10n.errorMsgTimeout,
        UnauthorizedException() when message == const UnauthorizedException().message => l10n.errorMsgSessionExpired,
        ForbiddenException() when message == const ForbiddenException().message => l10n.errorMsgForbidden,
        NotFoundException() when message == const NotFoundException().message => l10n.errorMsgNotFound,
        ConflictException() when message == const ConflictException().message => l10n.errorMsgConflict,
        ValidationException() when message == const ValidationException().message => l10n.errorMsgValidation,
        FeatureUnavailableException() when message == const FeatureUnavailableException().message =>
          l10n.errorMsgFeatureUnavailable,
        ServerException() when message == const ServerException().message => l10n.errorMsgServer,
        UnknownException() when message == const UnknownException().message => l10n.errorMsgUnknown,
        _ => message,
      };
}
