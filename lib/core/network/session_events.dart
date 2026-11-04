import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionEvent { expired }

/// Lets the network layer tell the auth layer that the session can no longer
/// be refreshed, without the two depending on each other directly.
class SessionEvents {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;

  void emit(SessionEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  Future<void> dispose() => _controller.close();
}

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});
