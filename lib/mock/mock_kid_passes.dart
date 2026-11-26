// DEVELOPMENT ONLY. Kid exit pass rules of the mock backend: who may get a
// pass, the time window checks at the gate, and the flat's notifications.

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../core/utils/json_reader.dart';
import '../features/auth/domain/app_user.dart';
import '../features/family/domain/household_member.dart';
import '../features/kid_pass/domain/kid_exit_pass.dart';
import '../features/notifications/domain/app_notification.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import 'mock_backend.dart';
import 'mock_emergency_alerts.dart';
import 'mock_family.dart';

/// Furthest ahead a pass can start.
const kidPassMaxAdvance = Duration(days: 7);

void seedKidPasses(MockBackend b) {
  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  FlatRef flat(String id) => b.flats.firstWhere((f) => f.id == id);
  TimelineEvent ev(String title, DateTime at, {String? actor, String? description, KidPassStatus? status}) => TimelineEvent(
        title: title,
        at: at,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );
  const guard = 'Ramesh Yadav';

  // Kabir's pass from yesterday evening, used and closed.
  final yFrom = today.subtract(const Duration(days: 1)).add(const Duration(hours: 17));
  b.kidPasses.add(KidExitPass(
    id: 'kxp_1001',
    flat: flat('flat_A_1204'),
    childMemberId: 'fm_2',
    childName: 'Kabir Mehta',
    validFrom: yFrom,
    validUntil: yFrom.add(const Duration(hours: 2)),
    status: KidPassStatus.returned,
    createdByName: 'Aarav Mehta',
    createdByMobile: '9876543210',
    createdAt: yFrom.subtract(const Duration(minutes: 20)),
    note: 'Cricket practice at the ground',
    exitAt: yFrom.add(const Duration(minutes: 8)),
    exitGate: b.mainGate,
    exitRecordedBy: guard,
    returnAt: yFrom.add(const Duration(minutes: 104)),
    returnRecordedBy: guard,
    history: [
      ev('Pass created', yFrom.subtract(const Duration(minutes: 20)), actor: 'Aarav Mehta', status: KidPassStatus.active),
      ev('Left the society', yFrom.add(const Duration(minutes: 8)), actor: guard, description: b.mainGate.name, status: KidPassStatus.exited),
      ev('Back home', yFrom.add(const Duration(minutes: 104)), actor: guard, description: b.mainGate.name, status: KidPassStatus.returned),
    ],
  ));

  // Out right now (Anaya) and ready to leave (Ishaan), for the guard demo.
  final anayaFrom = now.subtract(const Duration(hours: 1));
  final anayaOut = now.subtract(const Duration(minutes: 40));
  b.kidPasses.add(KidExitPass(
    id: 'kxp_2001',
    flat: flat('flat_C_1101'),
    childMemberId: 'fm_c1101_2',
    childName: 'Anaya Menon',
    validFrom: anayaFrom,
    validUntil: now.add(const Duration(hours: 1)),
    status: KidPassStatus.exited,
    createdByName: 'Kavya Menon',
    createdByMobile: '9845012345',
    createdAt: anayaFrom.subtract(const Duration(minutes: 5)),
    companion: 'Riya (classmate)',
    note: 'Dance class',
    exitAt: anayaOut,
    exitGate: b.mainGate,
    exitRecordedBy: guard,
    history: [
      ev('Pass created', anayaFrom.subtract(const Duration(minutes: 5)), actor: 'Kavya Menon', status: KidPassStatus.active),
      ev('Left the society', anayaOut, actor: guard, description: b.mainGate.name, status: KidPassStatus.exited),
    ],
  ));
  final ishaanFrom = now.subtract(const Duration(minutes: 10));
  b.kidPasses.add(KidExitPass(
    id: 'kxp_2002',
    flat: flat('flat_B_904'),
    childMemberId: 'fm_b904_2',
    childName: 'Ishaan Sharma',
    validFrom: ishaanFrom,
    validUntil: now.add(const Duration(hours: 2)),
    status: KidPassStatus.active,
    createdByName: 'Rahul Sharma',
    createdByMobile: '9822334455',
    createdAt: ishaanFrom.subtract(const Duration(minutes: 3)),
    note: 'Going to the park',
    history: [
      ev('Pass created', ishaanFrom.subtract(const Duration(minutes: 3)), actor: 'Rahul Sharma', status: KidPassStatus.active),
    ],
  ));
}

extension MockKidPasses on MockBackend {
  KidExitPass kidPassById(String id) {
    expireKidPasses();
    for (final pass in kidPasses) {
      if (pass.id == id) return pass;
    }
    throw const NotFoundException('This pass no longer exists.');
  }

  bool canSeeKidPass(AppUser user, KidExitPass pass) =>
      user.role == UserRole.guard || (user.resident?.flats.contains(pass.flat) ?? false);

  /// Current passes: out first (overdue first), then valid now, then later.
  /// Past passes: most recent first.
  List<KidExitPass> kidPassesVisibleTo(AppUser user, KidPassScope scope) {
    expireKidPasses();
    final now = this.now;
    final visible = kidPasses
        .where((p) => canSeeKidPass(user, p) && (p.isCurrent == (scope == KidPassScope.current)))
        .toList();
    if (scope == KidPassScope.current) {
      int rank(KidExitPass p) => p.isOverdueAt(now) ? 0 : (p.status == KidPassStatus.exited ? 1 : (p.canExitAt(now) ? 2 : 3));
      visible.sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : a.validFrom.compareTo(b.validFrom);
      });
    } else {
      DateTime last(KidExitPass p) => p.returnAt ?? p.validUntil;
      visible.sort((a, b) => last(b).compareTo(last(a)));
    }
    return visible;
  }

  /// Passes whose window ended unused become expired (server-side job).
  void expireKidPasses() {
    final now = this.now;
    for (var i = 0; i < kidPasses.length; i++) {
      final pass = kidPasses[i];
      if (pass.status == KidPassStatus.active && now.isAfter(pass.validUntil)) {
        kidPasses[i] = pass.copyWith(
          status: KidPassStatus.expired,
          history: [...pass.history, _event('Pass expired unused', status: KidPassStatus.expired)],
        );
      }
    }
  }

  KidExitPass createKidPass(FlatRef flat, NewKidExitPass draft, {required AppUser createdBy}) {
    expireKidPasses();
    final child = (familyMembers[flat.id] ?? const <HouseholdMember>[])
        .where((m) => m.id == draft.childMemberId)
        .firstOrNull;
    final companion = _clean(draft.companion);
    final note = _clean(draft.note);
    final now = this.now;

    final errors = <String, String>{
      if (child == null)
        'child': 'Choose one of your children'
      else if (!child.isMinor)
        'child': 'Only children under 18 need a pass',
      if (!draft.validUntil.isAfter(draft.validFrom))
        'validUntil': 'The end time must be after the start time'
      else if (!draft.validUntil.isAfter(now))
        'validUntil': 'This time window has already passed'
      else if (draft.validUntil.difference(draft.validFrom) > kidPassMaxWindow)
        'validUntil': 'A pass can cover at most ${Formatters.duration(kidPassMaxWindow)}',
      if (draft.validFrom.isAfter(now.add(kidPassMaxAdvance))) 'validFrom': 'Passes can start at most 7 days ahead',
      if ((companion?.length ?? 0) > kidPassTextMaxLength) 'companion': 'Keep this under $kidPassTextMaxLength characters',
      if ((note?.length ?? 0) > kidPassTextMaxLength) 'note': 'Keep this under $kidPassTextMaxLength characters',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);

    final overlapping = kidPasses.any((p) =>
        p.childMemberId == child!.id &&
        p.isCurrent &&
        p.validFrom.isBefore(draft.validUntil) &&
        draft.validFrom.isBefore(p.validUntil));
    if (overlapping) {
      throw ConflictException('${child!.name} already has a pass for this time. Cancel it or pick another time.');
    }

    final pass = KidExitPass(
      id: nextId('kxp'),
      flat: flat,
      childMemberId: child!.id,
      childName: child.name,
      validFrom: draft.validFrom,
      validUntil: draft.validUntil,
      status: KidPassStatus.active,
      createdByName: createdBy.displayName,
      createdByMobile: createdBy.mobile,
      createdAt: now,
      companion: companion,
      note: note,
      history: [_event('Pass created', actor: createdBy.displayName, status: KidPassStatus.active)],
    );
    kidPasses.insert(0, pass);
    return pass;
  }

  KidExitPass cancelKidPass(String id, {required String actor}) {
    final pass = kidPassById(id);
    if (pass.status != KidPassStatus.active) {
      throw ConflictException(switch (pass.status) {
        KidPassStatus.exited => '${Formatters.firstName(pass.childName)} has already left. Security will record the return.',
        KidPassStatus.cancelled => 'This pass is already cancelled.',
        _ => 'This pass is no longer active.',
      });
    }
    return _save(pass.copyWith(
      status: KidPassStatus.cancelled,
      history: [...pass.history, _event('Cancelled by parent', actor: actor, status: KidPassStatus.cancelled)],
    ));
  }

  KidExitPass markKidExit(String id, {required AppUser guard}) {
    final pass = kidPassById(id);
    final now = this.now;
    switch (pass.status) {
      case KidPassStatus.cancelled:
        throw const ConflictException('The parents cancelled this pass. Do not let the child leave; call the flat.');
      case KidPassStatus.expired:
        throw const ConflictException('This pass has expired. Do not let the child leave; call the flat.');
      case KidPassStatus.exited:
        throw const ConflictException('The exit is already recorded.');
      case KidPassStatus.returned:
        throw const ConflictException('This pass was already used. The parents need to create a new one.');
      case KidPassStatus.active:
        break;
    }
    if (!pass.canExitAt(now)) {
      throw ConflictException(
        'This pass starts at ${Formatters.smartDateTime(pass.validFrom)}. Ask the child to wait or call the flat.',
      );
    }
    final gate = guard.guard?.gate;
    final updated = _save(pass.copyWith(
      status: KidPassStatus.exited,
      exitAt: now,
      exitGate: gate,
      exitRecordedBy: guard.displayName,
      history: [
        ...pass.history,
        _event('Left the society', actor: guard.displayName, description: gate?.name, status: KidPassStatus.exited),
      ],
    ));
    final firstName = Formatters.firstName(pass.childName);
    _notifyFlat(
      pass,
      title: '$firstName left the society',
      body: '${gate?.name ?? 'Gate'} · ${Formatters.time(now)} · '
          '${pass.companion == null ? 'alone' : 'with ${pass.companion}'}. Expected back by ${Formatters.time(pass.validUntil)}.',
    );
    return updated;
  }

  KidExitPass markKidReturn(String id, {required AppUser guard}) {
    final pass = kidPassById(id);
    if (pass.status != KidPassStatus.exited) {
      throw ConflictException(pass.status == KidPassStatus.returned
          ? 'The return is already recorded.'
          : 'This child has not been recorded as leaving.');
    }
    final now = this.now;
    final gate = guard.guard?.gate;
    final updated = _save(pass.copyWith(
      status: KidPassStatus.returned,
      returnAt: now,
      returnRecordedBy: guard.displayName,
      history: [
        ...pass.history,
        _event('Back home', actor: guard.displayName, description: gate?.name, status: KidPassStatus.returned),
      ],
    ));
    _notifyFlat(
      pass,
      title: '${Formatters.firstName(pass.childName)} is back',
      body: 'Came in through ${gate?.name ?? 'the gate'} at ${Formatters.time(now)}.',
    );
    return updated;
  }

  // ------------------------------------------------------------- simulators

  /// A parent of a flat without a demo account issues a pass for now.
  KidExitPass simulateKidPass() {
    expireKidPasses();
    final now = this.now;
    for (final entry in familyMembers.entries) {
      for (final child in entry.value.where((m) => m.isMinor)) {
        final busy = kidPasses.any((p) => p.childMemberId == child.id && p.isCurrent);
        if (busy) continue;
        final flat = anyFlatById(entry.key);
        final parent = householdOf(flat).where((m) => !m.isMinor && m.mobile != null).firstOrNull;
        final pass = KidExitPass(
          id: nextId('kxp'),
          flat: flat,
          childMemberId: child.id,
          childName: child.name,
          validFrom: now,
          validUntil: now.add(const Duration(hours: 2)),
          status: KidPassStatus.active,
          createdByName: parent?.name ?? 'Parent of ${flat.label}',
          createdByMobile: parent?.mobile,
          createdAt: now,
          note: 'Going to the market',
          history: [_event('Pass created', actor: parent?.name, status: KidPassStatus.active)],
        );
        kidPasses.insert(0, pass);
        return pass;
      }
    }
    throw const ConflictException('Every child already has a pass. Record a return first.');
  }

  /// Security records the next step for a pass of [flats]: a return if a
  /// child is out, otherwise the exit of a pass that is valid now.
  KidExitPass simulateSecurityKidUpdate(List<FlatRef> flats) {
    expireKidPasses();
    final guard = dutyGuard();
    if (guard == null) throw const ConflictException('No security staff account is available.');
    final mine = kidPasses.where((p) => flats.contains(p.flat)).toList();
    final out = mine.where((p) => p.status == KidPassStatus.exited).firstOrNull;
    if (out != null) return markKidReturn(out.id, guard: guard);
    final ready = mine.where((p) => p.canExitAt(now)).firstOrNull;
    if (ready != null) return markKidExit(ready.id, guard: guard);
    throw const ConflictException('No pass is valid right now. Create one for now first.');
  }

  // ---------------------------------------------------------------- helpers

  KidExitPass _save(KidExitPass pass) {
    kidPasses[kidPasses.indexWhere((p) => p.id == pass.id)] = pass;
    return pass;
  }

  TimelineEvent _event(String title, {String? actor, String? description, KidPassStatus? status}) => TimelineEvent(
        title: title,
        at: now,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );

  void _notifyFlat(KidExitPass pass, {required String title, required String body}) {
    for (final resident in residentsOfFlat(pass.flat)) {
      notify(resident.user.id, type: NotificationType.kidExitUpdate, title: title, body: body, referenceId: pass.id);
    }
  }

  static String? _clean(String? text) {
    final trimmed = text?.trim();
    return (trimmed?.isEmpty ?? true) ? null : trimmed;
  }
}
