import 'package:flutter/foundation.dart';

import '../../core/utils/json_reader.dart';

/// A configurable category value (visitor type, delivery category, staff
/// category, complaint category...). Values come from the backend so they can
/// change without an app release.
@immutable
class LookupItem {
  const LookupItem({required this.code, required this.label, this.requiresApproval});

  factory LookupItem.fromJson(Map<String, dynamic> json) => LookupItem(
        code: json.reqString('code'),
        label: json.reqString('label'),
        requiresApproval: json['requiresApproval'] is bool ? json['requiresApproval'] as bool : null,
      );

  final String code;
  final String label;

  /// Delivery categories only: whether the resident must approve entry.
  final bool? requiresApproval;

  @override
  bool operator ==(Object other) => other is LookupItem && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Finds the label for [code], falling back to a humanised version of it.
String lookupLabel(List<LookupItem> items, String code) {
  for (final item in items) {
    if (item.code == code) return item.label;
  }
  if (code.isEmpty) return code;
  final words = code.toLowerCase().split(RegExp(r'[_\s]+'));
  return words.map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' ');
}
