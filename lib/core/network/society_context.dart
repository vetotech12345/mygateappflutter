import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/storage_providers.dart';
import 'auth_interceptor.dart';

/// Society the user asked the backend to work in, sent as `X-Society-Id`.
///
/// Only users with several society memberships ever set it. `null` lets the
/// backend pick the user's default society. The backend validates the id
/// against the caller's memberships on every request, so this value never
/// grants access by itself. Persisted across restarts and cleared with the
/// rest of the user data on logout.
class SocietyContext extends Notifier<String?> {
  @override
  String? build() => ref.watch(appPreferencesProvider).selectedSocietyId;

  Future<void> select(String? societyId) async {
    await ref.read(appPreferencesProvider).setSelectedSocietyId(societyId);
    state = societyId;
  }
}

final societyContextProvider = NotifierProvider<SocietyContext, String?>(SocietyContext.new);

/// Adds `X-Society-Id` to authenticated requests when a society is selected.
class SocietyContextInterceptor extends Interceptor {
  SocietyContextInterceptor(this._societyId);

  static const header = 'X-Society-Id';

  final String? Function() _societyId;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[AuthFlags.skipAuth] != true && !options.headers.containsKey(header)) {
      final societyId = _societyId();
      if (societyId != null && societyId.isNotEmpty) options.headers[header] = societyId;
    }
    handler.next(options);
  }
}
