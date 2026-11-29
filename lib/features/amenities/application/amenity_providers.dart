import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/feature_backend.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/amenity_repository_impl.dart';
import '../data/mock_amenity_repository.dart';
import '../domain/amenity.dart';

final amenityBackendProvider = Provider<FeatureBackend>((ref) {
  final config = ref.watch(appConfigProvider);
  return FeatureBackend.resolve(config, serverHasIt: config.amenityApiEnabled);
});

/// Whether amenity booking entry points are shown.
final amenitiesAvailableProvider =
    Provider<bool>((ref) => ref.watch(amenityBackendProvider) != FeatureBackend.unavailable);

final amenityRepositoryProvider = Provider<AmenityRepository>((ref) {
  return switch (ref.watch(amenityBackendProvider)) {
    FeatureBackend.mock => MockAmenityRepository(ref.watch(mockBackendProvider)),
    FeatureBackend.live => AmenityRepositoryImpl(ref.watch(apiClientProvider)),
    FeatureBackend.unavailable => const UnavailableAmenityRepository(),
  };
});

void _watchSession(Ref ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
}

final amenitiesProvider = FutureProvider.autoDispose<List<Amenity>>((ref) {
  _watchSession(ref);
  return ref.watch(amenityRepositoryProvider).getAmenities();
});

final amenityProvider = FutureProvider.autoDispose.family<Amenity, String>((ref, id) {
  _watchSession(ref);
  return ref.watch(amenityRepositoryProvider).getAmenity(id);
});

final amenitySlotsProvider =
    FutureProvider.autoDispose.family<List<AmenitySlot>, ({String amenityId, DateTime day})>((ref, args) {
  _watchSession(ref);
  return ref.watch(amenityRepositoryProvider).getSlots(args.amenityId, args.day);
});

class AmenityBookingListNotifier extends PagedNotifier<AmenityBooking> {
  AmenityBookingListNotifier(this.scope);

  final AmenityBookingScope scope;

  @override
  Future<PagedState<AmenityBooking>> build() {
    _watchSession(ref);
    return super.build();
  }

  @override
  Future<Paginated<AmenityBooking>> fetchPage(int page, int pageSize) =>
      ref.read(amenityRepositoryProvider).getBookings(scope: scope, page: page, size: pageSize);
}

final amenityBookingListProvider = AsyncNotifierProvider.autoDispose
    .family<AmenityBookingListNotifier, PagedState<AmenityBooking>, AmenityBookingScope>(AmenityBookingListNotifier.new);

final amenityBookingProvider = FutureProvider.autoDispose.family<AmenityBooking, String>((ref, id) {
  _watchSession(ref);
  return ref.watch(amenityRepositoryProvider).getBooking(id);
});

class AmenityActions {
  AmenityActions(this._ref);

  final Ref _ref;

  AmenityRepository get _repository => _ref.read(amenityRepositoryProvider);

  Future<AmenityBooking> book(NewAmenityBooking booking) => _run(() => _repository.book(booking));

  Future<AmenityBooking> cancel(String id) => _run(() => _repository.cancel(id));

  Future<AmenityBooking> _run(Future<AmenityBooking> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final amenityActionsProvider = Provider<AmenityActions>(AmenityActions.new);
