import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../constants/app_constants.dart';

/// Date, time and text formatting used across the app, in the current app
/// language ([CurrentStrings]).
abstract final class Formatters {
  static final _formats = <String, DateFormat>{};

  static DateFormat _format(String pattern) {
    final locale = CurrentStrings.dateLocale;
    return _formats.putIfAbsent('$pattern|$locale', () => DateFormat(pattern, locale));
  }

  static String time(DateTime value) => _format('h:mm a').format(value);
  static String date(DateTime value) => _format('d MMM yyyy').format(value);
  static String shortDate(DateTime value) => _format('d MMM').format(value);
  static String dateTime(DateTime value) => _format('d MMM, h:mm a').format(value);
  static String weekdayDate(DateTime value) => _format('EEE, d MMM').format(value);

  /// "Today, 10:30 AM", "Yesterday, 6:05 PM" or "3 Nov, 9:00 AM".
  static String smartDateTime(DateTime value, {DateTime? now}) {
    final strings = CurrentStrings.value;
    final reference = now ?? DateTime.now();
    if (isSameDay(value, reference)) return strings.todayAt(time(value));
    if (isSameDay(value, reference.subtract(const Duration(days: 1)))) return strings.yesterdayAt(time(value));
    if (isSameDay(value, reference.add(const Duration(days: 1)))) return strings.tomorrowAt(time(value));
    return dateTime(value);
  }

  /// "Just now", "5 min ago", "3 h ago", "Yesterday", "3 Nov".
  static String relative(DateTime value, {DateTime? now}) {
    final strings = CurrentStrings.value;
    final reference = now ?? DateTime.now();
    final diff = reference.difference(value);
    if (diff.isNegative) return smartDateTime(value, now: reference);
    if (diff.inMinutes < 1) return strings.justNow;
    if (diff.inMinutes < 60) return strings.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24 && isSameDay(value, reference)) return strings.hoursAgo(diff.inHours);
    if (isSameDay(value, reference.subtract(const Duration(days: 1)))) return strings.yesterday;
    if (diff.inDays < 7) return _format('EEEE').format(value);
    return shortDate(value);
  }

  /// "1 h 20 min", "45 min".
  static String duration(Duration value) {
    final strings = CurrentStrings.value;
    if (value.inMinutes < 1) return strings.durationUnderMinute;
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    if (hours == 0) return strings.durationMinutes(minutes);
    if (minutes == 0) return strings.durationHours(hours);
    return strings.durationHoursMinutes(hours, minutes);
  }

  static String greeting({DateTime? now}) {
    final strings = CurrentStrings.value;
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return strings.greetingMorning;
    if (hour < 17) return strings.greetingAfternoon;
    return strings.greetingEvening;
  }

  /// "+91 98765 43210".
  static String mobile(String digits) {
    if (digits.length != AppConstants.mobileLength) return digits;
    return '${AppConstants.countryCode} ${digits.substring(0, 5)} ${digits.substring(5)}';
  }

  /// "+91 ••••• •3210".
  static String maskedMobile(String digits) {
    if (digits.length < 4) return digits;
    return '${AppConstants.countryCode} ••••• •${digits.substring(digits.length - 4)}';
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  static String firstName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// English only ("3 votes"). Translated screens use plural messages from
  /// the ARB files instead.
  static String plural(int count, String singular, [String? pluralForm]) {
    return '$count ${count == 1 ? singular : (pluralForm ?? '${singular}s')}';
  }

  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime startOfDay(DateTime value) => DateTime(value.year, value.month, value.day);
}
