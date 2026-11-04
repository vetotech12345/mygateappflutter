import '../errors/app_exception.dart';

/// Null-safe readers for decoded JSON. Missing required fields raise a
/// [ServerException] instead of a raw cast error.
extension JsonReader on Map<String, dynamic> {
  Never _missing(String key) {
    throw ServerException('Unexpected response from server (missing "$key").');
  }

  String reqString(String key) {
    final value = this[key];
    if (value == null) _missing(key);
    return value.toString();
  }

  String? optString(String key) {
    final value = this[key];
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }

  int? optInt(String key) {
    final value = this[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  int intOr(String key, int fallback) => optInt(key) ?? fallback;

  bool boolOr(String key, bool fallback) {
    final value = this[key];
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return fallback;
  }

  DateTime? optDate(String key) {
    final value = this[key];
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toLocal();
  }

  DateTime reqDate(String key) => optDate(key) ?? _missing(key);

  Map<String, dynamic>? optObject(String key) {
    final value = this[key];
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    return null;
  }

  Map<String, dynamic> reqObject(String key) => optObject(key) ?? _missing(key);

  List<Map<String, dynamic>> objectList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return value.whereType<Map<dynamic, dynamic>>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList();
  }

  List<String> stringList(String key) {
    final value = this[key];
    if (value is! List) return const [];
    return value.where((e) => e != null).map((e) => e.toString()).toList();
  }
}

/// Parses an enum from a backend string such as `IN_PROGRESS`.
T enumFromWire<T extends Enum>(List<T> values, String? wire, T fallback) =>
    enumFromWireOrNull(values, wire) ?? fallback;

T? enumFromWireOrNull<T extends Enum>(List<T> values, String? wire) {
  if (wire == null) return null;
  final normalized = wire.replaceAll('_', '').replaceAll('-', '').toLowerCase();
  for (final value in values) {
    if (value.name.toLowerCase() == normalized) return value;
  }
  return null;
}

/// Converts `inProgress` to `IN_PROGRESS`.
String enumToWire(Enum value) {
  return value.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}').toUpperCase();
}

Map<String, dynamic> asJsonObject(Object? data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return data.map((k, v) => MapEntry(k.toString(), v));
  throw const ServerException('Unexpected response from server.');
}
