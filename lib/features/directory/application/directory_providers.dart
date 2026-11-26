import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/application/auth_providers.dart';
import '../data/directory_repository_impl.dart';
import '../data/mock_directory_repository.dart';
import '../domain/directory.dart';

final directoryRepositoryProvider = Provider<DirectoryRepository>((ref) {
  return selectRepository<DirectoryRepository>(
    ref,
    mock: MockDirectoryRepository.new,
    real: () => DirectoryRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

final societyContactsProvider = FutureProvider.autoDispose<List<SocietyContact>>((ref) {
  ref.watch(sessionKeyProvider);
  return ref.watch(directoryRepositoryProvider).getContacts();
});

class DirectoryListNotifier extends PagedNotifier<DirectoryEntry> {
  DirectoryListNotifier(this.query);

  final String query;

  @override
  int get pageSize => 50;

  @override
  Future<PagedState<DirectoryEntry>> build() {
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<DirectoryEntry>> fetchPage(int page, int pageSize) => ref
      .read(directoryRepositoryProvider)
      .getResidents(query: query.trim().isEmpty ? null : query.trim(), page: page, size: pageSize);
}

/// Residents matching a search (empty for everyone).
final directoryResidentsProvider =
    AsyncNotifierProvider.autoDispose.family<DirectoryListNotifier, PagedState<DirectoryEntry>, String>(
  DirectoryListNotifier.new,
);

/// Whether the signed-in resident shares their number. Optimistic toggle.
class ShowMyNumberNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    ref.watch(sessionKeyProvider);
    return ref.watch(directoryRepositoryProvider).getShowMyNumber();
  }

  Future<void> set(bool show) async {
    final previous = state.value ?? false;
    state = AsyncData(show);
    try {
      state = AsyncData(await ref.read(directoryRepositoryProvider).setShowMyNumber(show));
    } catch (_) {
      state = AsyncData(previous);
      rethrow;
    } finally {
      // Re-read the list so the caller's own entry shows the change.
      ref.invalidate(directoryResidentsProvider);
    }
  }
}

final showMyNumberProvider = AsyncNotifierProvider.autoDispose<ShowMyNumberNotifier, bool>(ShowMyNumberNotifier.new);
