import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/family_repository_impl.dart';
import '../data/mock_family_repository.dart';
import '../domain/household_member.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return selectRepository<FamilyRepository>(
    ref,
    mock: MockFamilyRepository.new,
    real: () => FamilyRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Everyone living in a flat, by flat id.
final householdProvider = FutureProvider.autoDispose.family<List<HouseholdMember>, String>((ref, flatId) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(familyRepositoryProvider).getMembers(flatId);
});

/// The signed-in resident's household split into "you" and everyone else.
class Household {
  const Household({required this.you, required this.others});

  /// `null` when the backend does not list the caller.
  final HouseholdMember? you;
  final List<HouseholdMember> others;

  List<HouseholdMember> get family => others.where((m) => !m.isRegisteredResident).toList();

  /// People other than the user who are alerted during an SOS.
  List<HouseholdMember> get emergencyContacts => others.where((m) => m.isReachable).toList();
}

/// Household of the resident's primary flat.
final myHouseholdProvider = FutureProvider.autoDispose<Household>((ref) async {
  final user = ref.watch(currentUserProvider);
  final flat = user?.resident?.primaryFlat;
  if (user == null || flat == null) return const Household(you: null, others: []);
  final members = await ref.watch(householdProvider(flat.id).future);
  final you = members.where((m) => m.userId == user.id).firstOrNull;
  return Household(you: you, others: members.where((m) => m != you).toList());
});

class FamilyActions {
  FamilyActions(this._ref);

  final Ref _ref;

  FamilyRepository get _repository => _ref.read(familyRepositoryProvider);

  Future<HouseholdMember> add(String flatId, FamilyMemberDraft draft) async {
    final member = await _repository.add(flatId, draft);
    _ref.read(liveRefreshProvider.notifier).bump();
    return member;
  }

  Future<HouseholdMember> update(String flatId, String memberId, FamilyMemberDraft draft) async {
    final member = await _repository.update(flatId, memberId, draft);
    _ref.read(liveRefreshProvider.notifier).bump();
    return member;
  }

  Future<void> remove(String flatId, String memberId) async {
    await _repository.remove(flatId, memberId);
    _ref.read(liveRefreshProvider.notifier).bump();
  }
}

final familyActionsProvider = Provider<FamilyActions>(FamilyActions.new);
