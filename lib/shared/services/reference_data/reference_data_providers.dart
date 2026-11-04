import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../features/auth/application/auth_providers.dart';
import '../../../mock/mock_providers.dart';
import '../../models/society_refs.dart';
import 'mock_reference_data_repository.dart';
import 'reference_data.dart';
import 'reference_data_repository_impl.dart';

final referenceDataRepositoryProvider = Provider<ReferenceDataRepository>((ref) {
  return selectRepository<ReferenceDataRepository>(
    ref,
    mock: MockReferenceDataRepository.new,
    real: () => ReferenceDataRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Categories and rules. Cached for the session.
final referenceDataProvider = FutureProvider<ReferenceData>((ref) async {
  ref.watch(sessionKeyProvider);
  return ref.watch(referenceDataRepositoryProvider).getReferenceData();
});

/// Synchronous access with defaults while loading (labels, chips).
final referenceDataOrDefaultsProvider = Provider<ReferenceData>((ref) {
  return ref.watch(referenceDataProvider).value ?? ReferenceData.defaults();
});

/// Flats in the signed-in user's society.
final societyFlatsProvider = FutureProvider<List<FlatRef>>((ref) async {
  ref.watch(sessionKeyProvider);
  return ref.watch(referenceDataRepositoryProvider).getSocietyFlats();
});
