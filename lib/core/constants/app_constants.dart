/// App-wide constants that are not design tokens.
abstract final class AppConstants {
  static const appName = 'SafeGate';
  static const appTagline = 'Your society, simplified';
  static const appVersion = '1.0.0';

  /// Links in the Settings footer; hidden while not set
  /// (`--dart-define=TERMS_URL=https://…`, `PRIVACY_URL`).
  static const termsUrl = String.fromEnvironment('TERMS_URL');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL');

  /// "Tell a friend": store link shared with the message, when set
  /// (`--dart-define=APP_SHARE_URL=https://…`).
  static const shareUrl = String.fromEnvironment('APP_SHARE_URL');

  static const countryCode = '+91';
  static const mobileLength = 10;
  static const otpLength = 6;
  static const otpResendSeconds = 30;

  static const defaultPageSize = 20;
  static const searchDebounce = Duration(milliseconds: 400);

  static const nameMaxLength = 60;
  static const purposeMaxLength = 120;
  static const complaintTitleMaxLength = 80;
  static const complaintDescriptionMaxLength = 1000;
  static const rejectReasonMaxLength = 200;
  static const notesMaxLength = 200;
  static const maxGuestsPerInvite = 20;
  static const maxPackages = 20;
  static const imageMaxDimension = 1600.0;
  static const imageQuality = 80;

  // Vehicles & parking (the backend enforces the real limits).
  static const vehicleMakeMaxLength = 30;
  static const vehicleModelMaxLength = 30;
  static const vehicleColorMaxLength = 20;
  static const parkingReasonMaxLength = 200;
  static const defaultVisitorParkingHours = 4;
}

/// Keys used for local (non-secure) preferences.
abstract final class PreferenceKeys {
  static const onboardingSeen = 'onboarding_seen';
  static const themeMode = 'theme_mode';
  static const languageCode = 'language_code';
  static const lastMobile = 'last_mobile';

  /// Society chosen by a user with several memberships (sent as X-Society-Id).
  static const selectedSocietyId = 'selected_society_id';
}

/// Keys used inside secure storage.
abstract final class SecureKeys {
  static const accessToken = 'auth_access_token';
  static const refreshToken = 'auth_refresh_token';
  static const accessTokenExpiry = 'auth_access_token_expiry';
  static const cachedUser = 'auth_cached_user';
}
