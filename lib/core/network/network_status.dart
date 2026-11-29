import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/services/live_refresh.dart';
import '../config/app_config.dart';

/// Whether the device has any network interface up. Behind an interface so
/// tests can drive it without the platform plugin.
abstract interface class ConnectivitySource {
  Future<bool> isOnline();
  Stream<bool> get onlineChanges;
}

class PluginConnectivitySource implements ConnectivitySource {
  final _connectivity = Connectivity();

  static bool _online(List<ConnectivityResult> results) => results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async {
    try {
      return _online(await _connectivity.checkConnectivity());
    } catch (_) {
      // No plugin (tests, unsupported platform): assume online and let
      // requests tell us otherwise.
      return true;
    }
  }

  @override
  Stream<bool> get onlineChanges => _connectivity.onConnectivityChanged.map(_online).handleError((Object _) {}).distinct();
}

/// `null` in mock mode, where there is no network to watch.
final connectivitySourceProvider = Provider<ConnectivitySource?>(
  (ref) => ref.watch(appConfigProvider).useMockData ? null : PluginConnectivitySource(),
);

@immutable
class NetworkStatus {
  const NetworkStatus({this.deviceOffline = false, this.showingSavedDataFrom});

  /// No network interface is up (airplane mode, no signal).
  final bool deviceOffline;

  /// Set when a list on screen came from the offline cache because the
  /// server could not be reached: the oldest save time shown. Cleared as
  /// soon as a request reaches the server again.
  final DateTime? showingSavedDataFrom;

  bool get hasProblem => deviceOffline || showingSavedDataFrom != null;

  @override
  bool operator ==(Object other) =>
      other is NetworkStatus && other.deviceOffline == deviceOffline && other.showingSavedDataFrom == showingSavedDataFrom;

  @override
  int get hashCode => Object.hash(deviceOffline, showingSavedDataFrom);
}

/// Combines the device's connectivity with what the network layer saw, and
/// refreshes every visible list when the connection comes back.
class NetworkStatusNotifier extends Notifier<NetworkStatus> {
  @override
  NetworkStatus build() {
    final source = ref.watch(connectivitySourceProvider);
    if (source != null) {
      final subscription = source.onlineChanges.listen(_onDeviceOnline);
      ref.onDispose(subscription.cancel);
      unawaited(source.isOnline().then(_onDeviceOnline));
    }
    return const NetworkStatus();
  }

  void _onDeviceOnline(bool online) {
    if (!ref.mounted) return;
    final cameBack = state.deviceOffline && online;
    state = NetworkStatus(deviceOffline: !online, showingSavedDataFrom: state.showingSavedDataFrom);
    if (cameBack) ref.read(liveRefreshProvider.notifier).bump();
  }

  /// A list was answered from the offline cache, saved at [savedAt].
  void servedFromCache(DateTime savedAt) {
    if (!ref.mounted) return;
    final current = state.showingSavedDataFrom;
    if (current != null && !savedAt.isBefore(current)) return;
    state = NetworkStatus(deviceOffline: state.deviceOffline, showingSavedDataFrom: savedAt);
  }

  /// A request got an answer from the server. If saved data was on screen,
  /// re-fetch everything so it is replaced with live data.
  void reachedServer() {
    if (!ref.mounted) return;
    if (state.showingSavedDataFrom == null && !state.deviceOffline) return;
    final hadSavedData = state.showingSavedDataFrom != null;
    state = const NetworkStatus();
    if (hadSavedData) ref.read(liveRefreshProvider.notifier).bump();
  }

  /// "Retry" on the banner: ask every visible list to load again.
  void retry() => ref.read(liveRefreshProvider.notifier).bump();
}

final networkStatusProvider = NotifierProvider<NetworkStatusNotifier, NetworkStatus>(NetworkStatusNotifier.new);
