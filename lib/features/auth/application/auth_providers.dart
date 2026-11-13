import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../mock/mock_providers.dart';
import '../data/auth_remote_data_source.dart';
import '../data/auth_repository_impl.dart';
import '../data/mock_auth_repository.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'auth_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return selectRepository<AuthRepository>(
    ref,
    mock: (backend) => MockAuthRepository(backend, storage),
    real: () => AuthRepositoryImpl(AuthRemoteDataSource(ref.watch(apiClientProvider)), storage),
  );
});

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

/// The signed-in user, or `null`. User-scoped providers watch this so their
/// cached data is dropped on logout or account switch.
final currentUserProvider = Provider<AppUser?>((ref) {
  final state = ref.watch(authControllerProvider);
  return state is AuthAuthenticated ? state.user : null;
});

/// Stable key for user-scoped caches. Includes the active society, so data
/// cached for one society is dropped when a multi-society user switches.
final sessionKeyProvider = Provider<String?>(
  (ref) => ref.watch(currentUserProvider.select((u) => u == null ? null : '${u.id}@${u.currentSocietyId ?? ''}')),
);
