// DEVELOPMENT ONLY. Gate pass rules of the mock backend: validation, codes,
// the one-time check at the gate and the flat's notifications.

import 'dart:math';

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../core/utils/json_reader.dart';
import '../core/utils/validators.dart';
import '../features/auth/domain/app_user.dart';
import '../features/gate_pass/domain/gate_pass.dart';
import '../features/notifications/domain/app_notification.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import 'mock_backend.dart';
import 'mock_emergency_alerts.dart';

/// Furthest ahead a pass can start.
const gatePassMaxAdvance = Duration(days: 7);

/// Longest rejection reason.
const gatePassReasonMaxLength = 200;

void seedGatePasses(MockBackend b) {
  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  FlatRef flat(String id) => b.flats.firstWhere((f) => f.id == id);
  TimelineEvent ev(String title, DateTime at, {String? actor, String? description, GatePassStatus? status}) => TimelineEvent(
        title: title,
        at: at,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );
  const guard = 'Ramesh Yadav';

  // Aarav's old washing machine, sold and collected yesterday.
  final soldFrom = today.subtract(const Duration(days: 1)).add(const Duration(hours: 10));
  final soldAt = soldFrom.add(const Duration(hours: 1, minutes: 15));
  b.gatePasses.add(GatePass(
    id: 'gp_1001',
    code: '503128',
    flat: flat('flat_A_1204'),
    purpose: GatePassPurpose.sale,
    items: const [GatePassItem(name: 'Washing machine (Whirlpool, top load)')],
    carrierName: 'Mahesh (buyer)',
    carrierMobile: '9812345670',
    vehicleNumber: 'MH12 QA 7781',
    validFrom: soldFrom,
    validUntil: soldFrom.add(const Duration(hours: 8)),
    status: GatePassStatus.exited,
    createdByName: 'Aarav Mehta',
    createdByMobile: '9876543210',
    createdAt: soldFrom.subtract(const Duration(hours: 1)),
    checkedAt: soldAt,
    checkedBy: guard,
    gate: b.mainGate,
    history: [
      ev('Pass created', soldFrom.subtract(const Duration(hours: 1)), actor: 'Aarav Mehta', status: GatePassStatus.active),
      ev('Items let out', soldAt, actor: guard, description: b.mainGate.name, status: GatePassStatus.exited),
    ],
  ));

  // For the guard demo: a shifting pass valid now, and a repair pickup later.
  final shiftFrom = now.subtract(const Duration(hours: 1));
  b.gatePasses.add(GatePass(
    id: 'gp_2001',
    code: '482913',
    flat: flat('flat_B_402'),
    purpose: GatePassPurpose.shifting,
    items: const [
      GatePassItem(name: 'Carton box', quantity: 6),
      GatePassItem(name: 'Study table'),
      GatePassItem(name: 'Plastic chair', quantity: 2),
    ],
    carrierName: 'Raju (Shree Packers)',
    carrierMobile: '9890011223',
    vehicleNumber: 'MH12 KT 4410',
    validFrom: shiftFrom,
    validUntil: now.add(const Duration(hours: 5)),
    status: GatePassStatus.active,
    createdByName: 'Sanjay Kulkarni',
    createdByMobile: '9823456701',
    createdAt: shiftFrom.subtract(const Duration(hours: 2)),
    history: [ev('Pass created', shiftFrom.subtract(const Duration(hours: 2)), actor: 'Sanjay Kulkarni', status: GatePassStatus.active)],
  ));
  final repairFrom = now.add(const Duration(hours: 3));
  b.gatePasses.add(GatePass(
    id: 'gp_2002',
    code: '719264',
    flat: flat('flat_C_1101'),
    purpose: GatePassPurpose.repair,
    items: const [GatePassItem(name: 'Microwave oven')],
    carrierName: 'Imran (ServiceFix)',
    validFrom: repairFrom,
    validUntil: repairFrom.add(const Duration(hours: 3)),
    status: GatePassStatus.active,
    createdByName: 'Kavya Menon',
    createdByMobile: '9845012345',
    createdAt: now.subtract(const Duration(minutes: 30)),
    history: [ev('Pass created', now.subtract(const Duration(minutes: 30)), actor: 'Kavya Menon', status: GatePassStatus.active)],
  ));
}

extension MockGatePasses on MockBackend {
  static final _random = Random();

  GatePass gatePassById(String id) {
    expireGatePasses();
    for (final pass in gatePasses) {
      if (pass.id == id) return pass;
    }
    throw const NotFoundException('This gate pass no longer exists.');
  }

  bool canSeeGatePass(AppUser user, GatePass pass) =>
      user.role == UserRole.guard || (user.resident?.flats.contains(pass.flat) ?? false);

  /// Current: valid now first, then by start time. Past: most recent first.
  List<GatePass> gatePassesVisibleTo(AppUser user, GatePassScope scope) {
    expireGatePasses();
    final now = this.now;
    final visible = gatePasses.where((p) => canSeeGatePass(user, p) && p.isCurrent == (scope == GatePassScope.current)).toList();
    if (scope == GatePassScope.current) {
      visible.sort((a, b) {
        final byValidity = (a.canExitAt(now) ? 0 : 1).compareTo(b.canExitAt(now) ? 0 : 1);
        return byValidity != 0 ? byValidity : a.validFrom.compareTo(b.validFrom);
      });
    } else {
      DateTime last(GatePass p) => p.checkedAt ?? p.validUntil;
      visible.sort((a, b) => last(b).compareTo(last(a)));
    }
    return visible;
  }

  /// Passes whose window ended unused become expired (server-side job).
  void expireGatePasses() {
    final now = this.now;
    for (var i = 0; i < gatePasses.length; i++) {
      final pass = gatePasses[i];
      if (pass.status == GatePassStatus.active && now.isAfter(pass.validUntil)) {
        gatePasses[i] = pass.copyWith(
          status: GatePassStatus.expired,
          history: [...pass.history, _event('Pass expired unused', status: GatePassStatus.expired)],
        );
      }
    }
  }

  /// The most recent pass with [code], whatever its state, so the guard sees
  /// why an old code no longer works.
  GatePass findGatePassByCode(String code) {
    expireGatePasses();
    final matches = gatePasses.where((p) => p.code == code.trim()).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (matches.isEmpty) {
      throw const NotFoundException('No gate pass matches this code. Check it with the person carrying the items.');
    }
    return matches.first;
  }

  GatePass createGatePass(FlatRef flat, NewGatePass draft, {required AppUser createdBy}) {
    expireGatePasses();
    final now = this.now;
    final items = [
      for (final item in draft.items)
        if (item.name.trim().isNotEmpty) GatePassItem(name: item.name.trim(), quantity: item.quantity),
    ];
    final carrier = draft.carrierName.trim();
    final mobile = Validators.normalizeMobile(draft.carrierMobile);
    final vehicle = draft.vehicleNumber?.trim().toUpperCase();

    final errors = <String, String>{
      if (items.isEmpty)
        'items': 'Add at least one item'
      else if (items.length > gatePassMaxItems)
        'items': 'A pass can list at most $gatePassMaxItems items'
      else if (items.any((i) => i.name.length < 2 || i.name.length > 60))
        'items': 'Every item needs a name of 2 to 60 characters'
      else if (items.any((i) => i.quantity < 1 || i.quantity > gatePassMaxQuantity))
        'items': 'Quantities must be between 1 and $gatePassMaxQuantity',
      'carrierName': ?Validators.text(carrier, field: 'Name', min: 2, max: 60),
      'carrierMobile': ?Validators.optionalMobile(mobile),
      'vehicleNumber': ?Validators.optionalVehicleNumber(vehicle),
      if (!draft.validUntil.isAfter(draft.validFrom))
        'validUntil': 'The end time must be after the start time'
      else if (!draft.validUntil.isAfter(now))
        'validUntil': 'This time window has already passed'
      else if (draft.validUntil.difference(draft.validFrom) > gatePassMaxWindow)
        'validUntil': 'A pass can cover at most ${Formatters.duration(gatePassMaxWindow)}',
      if (draft.validFrom.isAfter(now.add(gatePassMaxAdvance))) 'validFrom': 'Passes can start at most 7 days ahead',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);

    final pass = GatePass(
      id: nextId('gp'),
      code: _newCode(),
      flat: flat,
      purpose: draft.purpose,
      items: items,
      carrierName: carrier,
      carrierMobile: mobile.isEmpty ? null : mobile,
      vehicleNumber: (vehicle?.isEmpty ?? true) ? null : vehicle,
      validFrom: draft.validFrom,
      validUntil: draft.validUntil,
      status: GatePassStatus.active,
      createdByName: createdBy.displayName,
      createdByMobile: createdBy.mobile,
      createdAt: now,
      history: [_event('Pass created', actor: createdBy.displayName, status: GatePassStatus.active)],
    );
    gatePasses.insert(0, pass);
    return pass;
  }

  GatePass cancelGatePass(String id, {required String actor}) {
    final pass = gatePassById(id);
    if (pass.status != GatePassStatus.active) throw const ConflictException('Only a pass that has not been used can be cancelled.');
    return _save(pass.copyWith(
      status: GatePassStatus.cancelled,
      history: [...pass.history, _event('Cancelled by resident', actor: actor, status: GatePassStatus.cancelled)],
    ));
  }

  GatePass allowGatePassExit(String id, {required AppUser guard}) {
    final pass = gatePassById(id);
    final now = this.now;
    switch (pass.status) {
      case GatePassStatus.exited:
        throw const ConflictException('These items were already let out. A pass works only once.');
      case GatePassStatus.rejected:
        throw const ConflictException('This pass was stopped at the gate. The resident needs to create a new one.');
      case GatePassStatus.cancelled:
        throw const ConflictException('The resident cancelled this pass. Do not let the items out; call the flat.');
      case GatePassStatus.expired:
        throw const ConflictException('This pass has expired. Do not let the items out; call the flat.');
      case GatePassStatus.active:
        break;
    }
    if (!pass.canExitAt(now)) {
      throw ConflictException('This pass is valid from ${Formatters.smartDateTime(pass.validFrom)}. Ask them to come back then.');
    }
    final gate = guard.guard?.gate;
    final updated = _save(pass.copyWith(
      status: GatePassStatus.exited,
      checkedAt: now,
      checkedBy: guard.displayName,
      gate: gate,
      history: [...pass.history, _event('Items let out', actor: guard.displayName, description: gate?.name, status: GatePassStatus.exited)],
    ));
    _notifyFlat(
      pass,
      title: 'Your items left the society',
      body: '${Formatters.plural(pass.totalQuantity, 'item')} (${pass.purpose.label.toLowerCase()}) with ${pass.carrierName} · '
          '${gate?.name ?? 'Gate'} · ${Formatters.time(now)}.',
    );
    return updated;
  }

  GatePass rejectGatePass(String id, {required AppUser guard, required String reason}) {
    final pass = gatePassById(id);
    if (pass.status != GatePassStatus.active) throw const ConflictException('This pass is no longer active.');
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Please check the highlighted fields.', {'reason': 'Tell the resident why'});
    }
    if (trimmed.length > gatePassReasonMaxLength) {
      throw const ValidationException('Please check the highlighted fields.', {'reason': 'Keep the reason under $gatePassReasonMaxLength characters'});
    }
    final gate = guard.guard?.gate;
    final updated = _save(pass.copyWith(
      status: GatePassStatus.rejected,
      checkedAt: now,
      checkedBy: guard.displayName,
      gate: gate,
      rejectionReason: trimmed,
      history: [...pass.history, _event('Stopped at the gate', actor: guard.displayName, description: trimmed, status: GatePassStatus.rejected)],
    ));
    _notifyFlat(
      pass,
      title: 'Items stopped at the gate',
      body: '$trimmed. Create a new pass if they still need to go out.',
    );
    return updated;
  }

  // ------------------------------------------------------------- simulators

  /// A resident of a flat without a demo account creates a pass valid now.
  GatePass simulateGatePass() {
    const samples = [
      (GatePassPurpose.repair, [GatePassItem(name: 'Television (43 inch)')], 'Suresh (TV Care)'),
      (GatePassPurpose.donation, [GatePassItem(name: 'Bag of clothes', quantity: 3)], 'Asha (Goonj volunteer)'),
      (GatePassPurpose.sale, [GatePassItem(name: 'Bicycle')], 'Rohit (buyer)'),
    ];
    final (purpose, items, carrier) = samples[_random.nextInt(samples.length)];
    final candidates = flats.where((f) => residentsOfFlat(f).isEmpty).toList();
    final flat = candidates[_random.nextInt(candidates.length)];
    final now = this.now;
    final pass = GatePass(
      id: nextId('gp'),
      code: _newCode(),
      flat: flat,
      purpose: purpose,
      items: items,
      carrierName: carrier,
      validFrom: now,
      validUntil: now.add(const Duration(hours: 4)),
      status: GatePassStatus.active,
      createdByName: 'Resident of ${flat.label}',
      createdAt: now,
      history: [_event('Pass created', actor: 'Resident of ${flat.label}', status: GatePassStatus.active)],
    );
    gatePasses.insert(0, pass);
    return pass;
  }

  /// Security lets out the items of the first pass of [flats] valid now.
  GatePass simulateSecurityGatePassCheck(List<FlatRef> flats) {
    expireGatePasses();
    final guard = dutyGuard();
    if (guard == null) throw const ConflictException('No security staff account is available.');
    final ready = gatePasses.where((p) => flats.contains(p.flat) && p.canExitAt(now)).firstOrNull;
    if (ready == null) throw const ConflictException('No gate pass is valid right now. Create one for today first.');
    return allowGatePassExit(ready.id, guard: guard);
  }

  // ---------------------------------------------------------------- helpers

  String _newCode() {
    final open = gatePasses.where((p) => p.isCurrent).map((p) => p.code).toSet();
    while (true) {
      final code = (100000 + _random.nextInt(900000)).toString();
      if (!open.contains(code)) return code;
    }
  }

  GatePass _save(GatePass pass) {
    gatePasses[gatePasses.indexWhere((p) => p.id == pass.id)] = pass;
    return pass;
  }

  TimelineEvent _event(String title, {String? actor, String? description, GatePassStatus? status}) => TimelineEvent(
        title: title,
        at: now,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );

  void _notifyFlat(GatePass pass, {required String title, required String body}) {
    for (final resident in residentsOfFlat(pass.flat)) {
      notify(resident.user.id, type: NotificationType.gatePassUpdate, title: title, body: body, referenceId: pass.id);
    }
  }
}
