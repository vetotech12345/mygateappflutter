/// Registration-number format a society accepts. The backend sends it as
/// `vehicleNumberFormat` in the parking config; residents can switch a single
/// vehicle to [generic] for temporary or foreign plates. The backend validates
/// the number again either way.
enum VehicleNumberFormat {
  /// Indian plates: state code, RTO district, series and a 4-digit number
  /// (`MH 12 AB 1234`, `DL 3C AF 0012`, `KA 01 1234`) and the Bharat series
  /// (`22 BH 1234 AA`).
  india,

  /// 4–13 letters or digits (other jurisdictions, temporary registrations).
  generic,
}

/// Normalising, validating and formatting vehicle registration numbers.
abstract final class VehicleNumber {
  static final _separators = RegExp(r'[\s\-.]');
  static final _invalidChars = RegExp(r'[^A-Z0-9]');
  static final _india = RegExp(r'^([A-Z]{2})(\d{1,2})([A-Z]{0,3})(\d{4})$');
  static final _bharat = RegExp(r'^(\d{2})(BH)(\d{4})([A-Z]{1,2})$');
  static final _generic = RegExp(r'^[A-Z0-9]{4,13}$');

  static const minLength = 4;
  static const maxLength = 13;

  /// Upper case without spaces, hyphens or dots: `mh 12-ab 1234` → `MH12AB1234`.
  /// This is also the form the backend stores and searches.
  static String normalize(String? raw) => (raw ?? '').toUpperCase().replaceAll(_separators, '');

  static bool isValid(String? raw, VehicleNumberFormat format) {
    final value = normalize(raw);
    return switch (format) {
      VehicleNumberFormat.india => _india.hasMatch(value) || _bharat.hasMatch(value),
      VehicleNumberFormat.generic => _generic.hasMatch(value),
    };
  }

  /// Form validator. Returns an error message or `null`.
  static String? validate(String? raw, {VehicleNumberFormat format = VehicleNumberFormat.india, bool required = true}) {
    final value = normalize(raw);
    if (value.isEmpty) return required ? 'Enter the vehicle number' : null;
    if (_invalidChars.hasMatch(value)) return 'Use only letters and digits';
    if (value.length < minLength) return 'Vehicle number is too short';
    if (value.length > maxLength) return 'Vehicle number is too long';
    if (isValid(value, format)) return null;
    return format == VehicleNumberFormat.india
        ? 'Enter a valid Indian number, e.g. MH 12 AB 1234 or 22 BH 1234 AA'
        : 'Enter a valid vehicle number';
  }

  /// Lenient check used by search boxes: anything that could be part of a
  /// plate.
  static bool looksSearchable(String? raw) => normalize(raw).length >= 2 && !_invalidChars.hasMatch(normalize(raw));

  /// `MH12AB1234` → `MH 12 AB 1234`, `22BH1234AA` → `22 BH 1234 AA`. Numbers in
  /// other formats are returned normalised.
  static String display(String? raw) {
    final value = normalize(raw);
    final india = _india.firstMatch(value);
    if (india != null) {
      return [for (var i = 1; i <= 4; i++) india.group(i)!].where((part) => part.isNotEmpty).join(' ');
    }
    final bharat = _bharat.firstMatch(value);
    if (bharat != null) return [for (var i = 1; i <= 4; i++) bharat.group(i)!].join(' ');
    return value;
  }
}
