import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/offline_cache.dart';
import 'auth_providers.dart';

/// Points the offline cache at the signed-in user and society, and wipes it
/// on logout, session expiry or a switch to another account or society.
/// Watched by the app root.
final offlineCacheSyncProvider = Provider<void>((ref) {
  final cache = ref.watch(offlineCacheProvider);
  ref.listen<String?>(sessionKeyProvider, (previous, next) {
    if (previous != null && previous != next) unawaited(cache.clear());
    cache.scope = next;
  }, fireImmediately: true);
});
