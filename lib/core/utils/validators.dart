import '../../l10n/l10n.dart';
import '../constants/app_constants.dart';

/// Form validators. Each returns an error message or `null` when valid.
/// Messages are in the current app language ([CurrentStrings]); screens pass
/// a translated [field] name.
abstract final class Validators {
  static final _mobile = RegExp(r'^[6-9]\d{9}$');
  static final _otp = RegExp(r'^\d{6}$');
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _name = RegExp(r"^[A-Za-z][A-Za-z .'-]*$");
  static final _vehicle = RegExp(r'^[A-Z0-9 -]{4,13}$');
  static final _passCode = RegExp(r'^\d{6}$');

  static AppLocalizations get _s => CurrentStrings.value;

  static String? required(String? value, {String? field}) {
    if (value == null || value.trim().isEmpty) return _s.validationRequired(field ?? _s.validationThisField);
    return null;
  }

  /// Indian mobile number: 10 digits starting with 6-9. Spaces are ignored.
  static String? mobile(String? value) {
    final digits = normalizeMobile(value);
    if (digits.isEmpty) return _s.validationEnterMobile;
    if (digits.length != AppConstants.mobileLength) return _s.validationMobileDigits;
    if (!_mobile.hasMatch(digits)) return _s.validationMobileInvalid;
    return null;
  }

  static String? optionalMobile(String? value) {
    if (normalizeMobile(value).isEmpty) return null;
    return mobile(value);
  }

  static String? otp(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) return _s.validationEnterOtp;
    if (!_otp.hasMatch(code)) return _s.validationOtpDigits;
    return null;
  }

  static String? passCode(String? value) {
    final code = value?.trim() ?? '';
    if (!_passCode.hasMatch(code)) return _s.verifyCodeError;
    return null;
  }

  static String? personName(String? value, {String? field}) {
    final label = field ?? _s.validationName;
    final name = value?.trim() ?? '';
    if (name.isEmpty) return _s.validationRequired(label);
    if (name.length < 2) return _s.validationTooShort(label);
    if (name.length > AppConstants.nameMaxLength) return _s.validationTooLong(label);
    if (!_name.hasMatch(name)) return _s.validationLettersOnly(label);
    return null;
  }

  static String? optionalEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (!_email.hasMatch(email)) return _s.validationEmail;
    return null;
  }

  static String? optionalVehicleNumber(String? value) {
    final vehicle = value?.trim().toUpperCase() ?? '';
    if (vehicle.isEmpty) return null;
    if (!_vehicle.hasMatch(vehicle)) return _s.validationVehicleNumber;
    return null;
  }

  static String? text(String? value, {required String field, int min = 1, required int max}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return _s.validationRequired(field);
    if (text.length < min) return _s.validationMinChars(field, min);
    if (text.length > max) return _s.validationMaxChars(field, max);
    return null;
  }

  static String normalizeMobile(String? value) {
    var digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    return digits;
  }
}
