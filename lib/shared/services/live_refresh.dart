import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A counter that server-backed providers watch. Bumping it (e.g. when a push
/// notification arrives or after a mutation) re-fetches every visible list and
/// dashboard so the UI reflects the backend's latest state.
class LiveRefresh extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final liveRefreshProvider = NotifierProvider<LiveRefresh, int>(LiveRefresh.new);
