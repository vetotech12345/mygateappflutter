import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_reader.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/timeline_event.dart';
import '../../auth/domain/app_user.dart';
import '../domain/delivery.dart';

/// DEVELOPMENT ONLY. Approval requirements come from the category
/// configuration, as the backend would decide them.
class MockDeliveryRepository implements DeliveryRepository {
  MockDeliveryRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<Delivery>> getDeliveries(DeliveryQuery query) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final search = query.search?.trim().toLowerCase() ?? '';
    final results = _backend.deliveries.where((d) {
      if (!_canSee(user, d)) return false;
      final inScope = switch (query.scope) {
        DeliveryScope.pending => d.status == DeliveryStatus.pending,
        DeliveryScope.active => d.status == DeliveryStatus.approved || d.status == DeliveryStatus.entered,
        DeliveryScope.history => true,
      };
      if (!inScope) return false;
      if (query.from != null && d.requestedAt.isBefore(query.from!)) return false;
      if (search.isNotEmpty && !'${d.company} ${d.agentName} ${d.flat.label}'.toLowerCase().contains(search)) return false;
      return true;
    }).toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return Paginated.slice(results, page: query.page, pageSize: query.size);
  }

  @override
  Future<Delivery> getDelivery(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final delivery = _backend.deliveryById(id);
    if (!_canSee(user, delivery)) throw const ForbiddenException('This delivery is not linked to your flat.');
    return delivery;
  }

  @override
  Future<Delivery> create(NewDeliveryRequest request) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    final flat = _backend.flatById(request.flatId);
    final category = _backend.referenceData.deliveryCategories.where((c) => c.code == request.categoryCode).firstOrNull;
    if (category == null) throw const ValidationException('Select a valid delivery category.');
    final requiresApproval = category.requiresApproval ?? true;
    final status = requiresApproval ? DeliveryStatus.pending : DeliveryStatus.approved;
    final now = _backend.now;
    final gate = guard.guard!.gate;
    return _backend.addDelivery(Delivery(
      id: _backend.nextId('dlv'),
      categoryCode: category.code,
      company: request.company.trim(),
      agentName: request.agentName.trim(),
      agentMobile: request.agentMobile,
      flat: flat,
      gate: gate,
      status: status,
      requestedAt: now,
      requiresApproval: requiresApproval,
      decidedAt: requiresApproval ? null : now,
      packageCount: request.packageCount,
      notes: request.notes,
      history: [
        TimelineEvent(title: 'Arrived at ${gate.name}', at: now, actor: guard.displayName, status: enumToWire(DeliveryStatus.pending)),
        if (!requiresApproval)
          TimelineEvent(
            title: 'Allowed by society rules',
            description: '${category.label} deliveries do not need resident approval.',
            at: now,
            status: enumToWire(DeliveryStatus.approved),
          ),
      ],
    ));
  }

  @override
  Future<Delivery> approve(String id) => _decide(id, DeliveryStatus.approved);

  @override
  Future<Delivery> reject(String id) => _decide(id, DeliveryStatus.rejected);

  @override
  Future<Delivery> leaveAtGate(String id) => _decide(id, DeliveryStatus.leftAtGate);

  @override
  Future<Delivery> markEntry(String id) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    return _backend.deliveryEntry(id, actor: guard.displayName);
  }

  @override
  Future<Delivery> markExit(String id) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    return _backend.deliveryExit(id, actor: guard.displayName);
  }

  Future<Delivery> _decide(String id, DeliveryStatus decision) async {
    await _backend.simulateLatency();
    final resident = _backend.requireResident();
    final delivery = _backend.deliveryById(id);
    if (!resident.resident!.flats.contains(delivery.flat)) {
      throw const ForbiddenException('You can only respond to deliveries for your own flat.');
    }
    return _backend.decideDelivery(id, decision, actor: resident.displayName);
  }

  bool _canSee(AppUser user, Delivery delivery) {
    if (user.role == UserRole.resident) return user.resident?.flats.contains(delivery.flat) ?? false;
    return user.role == UserRole.guard;
  }

  AppUser _requireOnDutyGuard() {
    final guard = _backend.requireGuard(permission: GuardPermission.deliveryEntry);
    if (!guard.guard!.isOnDuty) {
      throw const ForbiddenException('Start your shift before recording gate entries.', 'GUARD_OFF_DUTY');
    }
    return guard;
  }
}
