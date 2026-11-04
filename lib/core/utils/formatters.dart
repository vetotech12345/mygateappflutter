import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

/// Date, time and text formatting used across the app.
abstract final class Formatters {
  static final _time = DateFormat('h:mm a');
  static final _date = DateFormat('d MMM yyyy');
  static final _shortDate = DateFormat('d MMM');
  static final _dateTime = DateFormat('d MMM, h:mm a');
  static final _weekday = DateFormat('EEE, d MMM');

  static String time(DateTime value) => _time.format(value);
  static String date(DateTime value) => _date.format(value);
  static String shortDate(DateTime value) => _shortDate.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String weekdayDate(DateTime value) => _weekday.format(value);

  /// "Today, 10:30 AM", "Yesterday, 6:05 PM" or "3 Nov, 9:00 AM".
  static String smartDateTime(DateTime value, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    if (isSameDay(value, reference)) return 'Today, ${time(value)}';
    if (isSameDay(value, reference.subtract(const Duration(days: 1)))) return 'Yesterday, ${time(value)}';
    if (isSameDay(value, reference.add(const Duration(days: 1)))) return 'Tomorrow, ${time(value)}';
    return dateTime(value);
  }

  /// "Just now", "5 min ago", "3 h ago", "Yesterday", "3 Nov".
  static String relative(DateTime value, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(value);
    if (diff.isNegative) return smartDateTime(value, now: reference);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24 && isSameDay(value, reference)) return '${diff.inHours} h ago';
    if (isSameDay(value, reference.subtract(const Duration(days: 1)))) return 'Yesterday';
    if (diff.inDays < 7) return DateFormat('EEEE').format(value);
    return shortDate(value);
  }

  /// "1 h 20 min", "45 min".
  static String duration(Duration value) {
    if (value.inMinutes < 1) return 'under a minute';
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    if (hours == 0) return '$minutes min';
    if (minutes == 0) return '$hours h';
    return '$hours h $minutes min';
  }

  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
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

  static String plural(int count, String singular, [String? pluralForm]) {
    return '$count ${count == 1 ? singular : (pluralForm ?? '${singular}s')}';
  }

  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime startOfDay(DateTime value) => DateTime(value.year, value.month, value.day);
}
