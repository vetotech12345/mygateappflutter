import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ids of items with an action in flight. Buttons read this to show a loading
/// state and to block duplicate submissions (e.g. double "Record exit").
class BusyIds extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Returns false if [id] is already busy.
  bool tryStart(String id) {
    if (state.contains(id)) return false;
    state = {...state, id};
    return true;
  }

  void finish(String id) => state = {...state}..remove(id);
}
