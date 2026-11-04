import '../constants/app_constants.dart';

/// Form validators. Each returns an error message or `null` when valid.
abstract final class Validators {
  static final _mobile = RegExp(r'^[6-9]\d{9}$');
  static final _otp = RegExp(r'^\d{6}$');
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _name = RegExp(r"^[A-Za-z][A-Za-z .'-]*$");
  static final _vehicle = RegExp(r'^[A-Z0-9 -]{4,13}$');
  static final _passCode = RegExp(r'^\d{6}$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  /// Indian mobile number: 10 digits starting with 6-9. Spaces are ignored.
  static String? mobile(String? value) {
    final digits = normalizeMobile(value);
    if (digits.isEmpty) return 'Enter a mobile number';
    if (digits.length != AppConstants.mobileLength) return 'Mobile number must be 10 digits';
    if (!_mobile.hasMatch(digits)) return 'Enter a valid Indian mobile number';
    return null;
  }

  static String? optionalMobile(String? value) {
    if (normalizeMobile(value).isEmpty) return null;
    return mobile(value);
  }

  static String? otp(String? value) {
    final code = value?.trim() ?? '';
    if (code.isEmpty) return 'Enter the 6-digit code';
    if (!_otp.hasMatch(code)) return 'The code must be 6 digits';
    return null;
  }

  static String? passCode(String? value) {
    final code = value?.trim() ?? '';
    if (!_passCode.hasMatch(code)) return 'Enter the 6-digit invite code';
    return null;
  }

  static String? personName(String? value, {String field = 'Name'}) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return '$field is required';
    if (name.length < 2) return '$field is too short';
    if (name.length > AppConstants.nameMaxLength) return '$field is too long';
    if (!_name.hasMatch(name)) return '$field can only contain letters';
    return null;
  }

  static String? optionalEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    if (!_email.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  static String? optionalVehicleNumber(String? value) {
    final vehicle = value?.trim().toUpperCase() ?? '';
    if (vehicle.isEmpty) return null;
    if (!_vehicle.hasMatch(vehicle)) return 'Enter a valid vehicle number';
    return null;
  }

  static String? text(String? value, {required String field, int min = 1, required int max}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$field is required';
    if (text.length < min) return '$field must be at least $min characters';
    if (text.length > max) return '$field must be under $max characters';
    return null;
  }

  static String normalizeMobile(String? value) {
    var digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) digits = digits.substring(2);
    return digits;
  }
}
