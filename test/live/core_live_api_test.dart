// End-to-end contract test for the core (non-parking) features against a
// running backend. Skipped by default.
//
// Drives the app's real repositories and DTOs (visitors, deliveries, domestic
// staff, complaints, notices, notifications, dashboards, profile) as the
// resident and the guard, so a field-name or enum mismatch fails here instead
// of on a phone.
//
// Needs the backend running with the dev profile (demo accounts, OTP 123456):
//   flutter test test/live/core_live_api_test.dart --dart-define=LIVE_API_BASE_URL=http://localhost:8080
//
// It creates data (visitors, deliveries, complaints, attendance) in that database.

import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/network/api_client.dart';
import 'package:society_app/core/network/auth_interceptor.dart';
import 'package:society_app/core/storage/token_storage.dart';
import 'package:society_app/features/auth/data/auth_remote_data_source.dart';
import 'package:society_app/features/auth/data/auth_repository_impl.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/auth/domain/auth_repository.dart';
import 'package:society_app/features/complaints/data/complaint_remote_data_source.dart';
import 'package:society_app/features/complaints/data/complaint_repository_impl.dart';
import 'package:society_app/features/complaints/domain/complaint.dart';
import 'package:society_app/features/deliveries/data/delivery_remote_data_source.dart';
import 'package:society_app/features/deliveries/data/delivery_repository_impl.dart';
import 'package:society_app/features/deliveries/domain/delivery.dart';
import 'package:society_app/features/domestic_help/data/domestic_help_remote_data_source.dart';
import 'package:society_app/features/domestic_help/data/domestic_help_repository_impl.dart';
import 'package:society_app/features/domestic_help/domain/domestic_staff.dart';
import 'package:society_app/features/guard/data/guard_repository_impl.dart';
import 'package:society_app/features/notices/data/notice_repository_impl.dart';
import 'package:society_app/features/notifications/data/notification_remote_data_source.dart';
import 'package:society_app/features/notifications/data/notification_repository_impl.dart';
import 'package:society_app/features/profile/data/profile_repository_impl.dart';
import 'package:society_app/features/resident/data/resident_repository_impl.dart';
import 'package:society_app/features/visitors/data/visitor_remote_data_source.dart';
import 'package:society_app/features/visitors/data/visitor_repository_impl.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';
import 'package:society_app/features/visitors/domain/visitor_repository.dart';

const _baseUrl = String.fromEnvironment('LIVE_API_BASE_URL');
const _otp = String.fromEnvironment('LIVE_API_OTP', defaultValue: '123456');

const _residentMobile = '9876543210';
const _guardMobile = '9876500001';

class _Session {
  _Session(this.api, this.auth, this.user);

  final ApiClient api;
  final AuthRepositoryImpl auth;
  final AppUser user;

  VisitorRepositoryImpl get visitors => VisitorRepositoryImpl(VisitorRemoteDataSource(api));
  DeliveryRepositoryImpl get deliveries => DeliveryRepositoryImpl(DeliveryRemoteDataSource(api));
  DomesticHelpRepositoryImpl get staff => DomesticHelpRepositoryImpl(DomesticHelpRemoteDataSource(api));
  ComplaintRepositoryImpl get complaints => ComplaintRepositoryImpl(ComplaintRemoteDataSource(api));
  NoticeRepositoryImpl get notices => NoticeRepositoryImpl(NoticeRemoteDataSource(api));
  NotificationRepositoryImpl get notifications => NotificationRepositoryImpl(NotificationRemoteDataSource(api));
  ResidentRepositoryImpl get resident => ResidentRepositoryImpl(ResidentRemoteDataSource(api));
  GuardRepositoryImpl get guard => GuardRepositoryImpl(GuardRemoteDataSource(api));
  ProfileRepositoryImpl get profile => ProfileRepositoryImpl(api);
}

Future<_Session> _signIn(String mobile) async {
  final storage = InMemoryTokenStorage();
  BaseOptions options() => BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      );
  final dio = Dio(options());
  final interceptor = AuthInterceptor(storage: storage, refreshClient: Dio(options()), onSessionExpired: () {})
    ..attach(dio);
  dio.interceptors.add(interceptor);
  final api = ApiClient(dio);
  final auth = AuthRepositoryImpl(AuthRemoteDataSource(api), storage);
  OtpChallenge challenge;
  try {
    challenge = await auth.requestOtp(mobile);
  } on AppException catch (error) {
    final wait = int.tryParse(RegExp(r'wait (\d+) seconds').firstMatch(error.message)?.group(1) ?? '');
    if (wait == null) rethrow;
    await Future<void>.delayed(Duration(seconds: wait + 1));
    challenge = await auth.requestOtp(mobile);
  }
  await auth.verifyOtp(challenge: challenge, otp: _otp);
  final user = await auth.fetchCurrentUser();
  return _Session(api, auth, user);
}

final _random = Random();
String _mobile() => '9${(100000000 + _random.nextInt(899999999))}';

void main() {
  final skip = _baseUrl.isEmpty ? 'Set --dart-define=LIVE_API_BASE_URL to run against a backend' : null;

  late _Session resident;
  late _Session guard;
  late String flatId;

  setUpAll(() async {
    if (skip != null) return;
    resident = await _signIn(_residentMobile);
    guard = await _signIn(_guardMobile);
    flatId = resident.user.resident!.primaryFlat.id;
    await guard.guard.setDuty(onDuty: true);
  });

  group('dashboards and profile', () {
    test('resident dashboard and activity parse', () async {
      await resident.resident.getDashboard();
      final activity = await resident.resident.getActivity();
      expect(activity.items, isA<List<Object>>());
    }, skip: skip);

    test('guard dashboard, activity and duty toggle', () async {
      await guard.guard.getDashboard();
      await guard.guard.getActivity();
      final off = await guard.guard.setDuty(onDuty: false);
      expect(off, isA<AppUser>());
      await guard.guard.setDuty(onDuty: true);
    }, skip: skip);

    test('profile update round-trips', () async {
      final original = resident.user.name;
      final updated = await resident.profile.updateProfile(name: '$original X', email: 'aarav@example.com');
      expect(updated.name, '$original X');
      await resident.profile.updateProfile(name: original, email: 'aarav@example.com');
    }, skip: skip);
  });

  group('visitors', () {
    test('walk-in: guard registers, resident approves, guard records entry and exit', () async {
      final created = await guard.visitors.createRequest(NewVisitorRequest(
        name: 'Live Walk-in',
        mobile: _mobile(),
        typeCode: 'GUEST',
        flatId: flatId,
        purpose: 'Visit',
      ));
      expect(created.status, VisitorStatus.pending);
      expect(created.flat.id, flatId);

      final pending = await resident.visitors.getVisitors(const VisitorQuery(scope: VisitorScope.pending, size: 50));
      expect(pending.items.map((v) => v.id), contains(created.id));

      final approved = await resident.visitors.approve(created.id);
      expect(approved.status, VisitorStatus.approved);
      final inside = await guard.visitors.markEntry(created.id);
      expect(inside.entryAt, isNotNull);
      final left = await guard.visitors.markExit(created.id);
      expect(left.exitAt, isNotNull);
      final detail = await resident.visitors.getVisitor(created.id);
      expect(detail.history, isNotEmpty);
    }, skip: skip);

    test('walk-in rejected by the resident cannot enter', () async {
      final created = await guard.visitors.createRequest(NewVisitorRequest(
        name: 'Live Rejected',
        mobile: _mobile(),
        typeCode: 'SERVICE',
        flatId: flatId,
        purpose: 'Sales',
      ));
      final rejected = await resident.visitors.reject(created.id, reason: 'Not expected');
      expect(rejected.status, VisitorStatus.rejected);
      await expectLater(guard.visitors.markEntry(created.id), throwsA(isA<AppException>()));
    }, skip: skip);

    test('invite: resident pre-approves, guard verifies the pass code', () async {
      final now = DateTime.now();
      final invite = await resident.visitors.invite(VisitorInvite(
        name: 'Live Guest',
        mobile: _mobile(),
        typeCode: 'GUEST',
        flatId: flatId,
        purpose: 'Dinner',
        validFrom: now.subtract(const Duration(minutes: 5)),
        validUntil: now.add(const Duration(hours: 6)),
        guestCount: 2,
      ));
      expect(invite.passCode, isNotEmpty);
      expect(invite.guestCount, 2);
      final verified = await guard.visitors.verifyPassCode(invite.passCode!);
      expect(verified.id, invite.id);
      await guard.visitors.markEntry(verified.id);
      await expectLater(guard.visitors.verifyPassCode('000000'), throwsA(isA<AppException>()));
    }, skip: skip);

    test('resident cancels a pending invite', () async {
      final now = DateTime.now();
      final invite = await resident.visitors.invite(VisitorInvite(
        name: 'Live Cancelled',
        mobile: _mobile(),
        typeCode: 'FAMILY',
        flatId: flatId,
        purpose: 'Visit',
        validFrom: now.add(const Duration(hours: 1)),
        validUntil: now.add(const Duration(hours: 5)),
      ));
      final cancelled = await resident.visitors.cancel(invite.id);
      expect(cancelled.status, VisitorStatus.cancelled);
    }, skip: skip);

    test('guard history lists visitors', () async {
      final history = await guard.visitors.getVisitors(const VisitorQuery(scope: VisitorScope.history, size: 20));
      expect(history.items, isNotEmpty);
    }, skip: skip);
  });

  group('deliveries', () {
    test('food delivery needs approval: approve, entry, exit', () async {
      final d = await guard.deliveries.create(NewDeliveryRequest(
        categoryCode: 'FOOD',
        company: 'Live Eats',
        agentName: 'Agent One',
        agentMobile: _mobile(),
        flatId: flatId,
      ));
      expect(d.requiresApproval, isTrue);
      expect(d.status, DeliveryStatus.pending);
      final pending = await resident.deliveries.getDeliveries(const DeliveryQuery(scope: DeliveryScope.pending));
      expect(pending.items.map((x) => x.id), contains(d.id));
      expect((await resident.deliveries.approve(d.id)).status, DeliveryStatus.approved);
      expect((await guard.deliveries.markEntry(d.id)).status, DeliveryStatus.entered);
      expect((await guard.deliveries.markExit(d.id)).status, DeliveryStatus.completed);
    }, skip: skip);

    test('food delivery: resident asks to leave it at the gate', () async {
      final d = await guard.deliveries.create(NewDeliveryRequest(
        categoryCode: 'FOOD',
        company: 'Live Eats',
        agentName: 'Agent Two',
        flatId: flatId,
      ));
      final left = await resident.deliveries.leaveAtGate(d.id);
      expect(left.status, isNot(DeliveryStatus.pending));
      await guard.deliveries.getDelivery(d.id);
    }, skip: skip);

    test('food delivery rejected', () async {
      final d = await guard.deliveries.create(NewDeliveryRequest(
        categoryCode: 'GROCERY',
        company: 'Live Mart',
        agentName: 'Agent Three',
        flatId: flatId,
        packageCount: 3,
        notes: 'Three bags',
      ));
      expect(d.packageCount, 3);
      expect((await resident.deliveries.reject(d.id)).status, DeliveryStatus.rejected);
    }, skip: skip);

    test('courier needs no approval and can enter directly', () async {
      final d = await guard.deliveries.create(NewDeliveryRequest(
        categoryCode: 'COURIER',
        company: 'Live Courier',
        agentName: 'Agent Four',
        flatId: flatId,
      ));
      expect(d.requiresApproval, isFalse);
      expect(d.status, isNot(DeliveryStatus.pending));
      await guard.deliveries.markEntry(d.id);
      final history = await guard.deliveries.getDeliveries(const DeliveryQuery(scope: DeliveryScope.active));
      expect(history.items, isA<List<Delivery>>());
    }, skip: skip);
  });

  group('domestic staff', () {
    test('guard checks a staff member in and out; attendance lists it', () async {
      final staff = await guard.staff.getStaff(const StaffQuery(size: 50));
      expect(staff.items, isNotEmpty, reason: 'demo data seeds domestic staff');
      var member = staff.items.first;
      if (member.isInside) member = await guard.staff.checkOut(member.id);
      final inside = await guard.staff.checkIn(member.id);
      expect(inside.isInside, isTrue);
      await expectLater(guard.staff.checkIn(member.id), throwsA(isA<AppException>()));
      final out = await guard.staff.checkOut(member.id);
      expect(out.isInside, isFalse);
      final attendance = await guard.staff.getAttendance(staffId: member.id);
      expect(attendance.items, isNotEmpty);
      await resident.staff.getStaff(const StaffQuery());
      await resident.staff.getStaffMember(member.id);
    }, skip: skip);
  });

  group('complaints, notices, notifications', () {
    test('resident raises a complaint and sees it', () async {
      final c = await resident.complaints.create(NewComplaint(
        categoryCode: 'PLUMBING',
        title: 'Live leak in kitchen',
        description: 'Water dripping under the sink since morning.',
        flatId: flatId,
      ));
      expect(c.status, ComplaintStatus.open);
      final list = await resident.complaints.getComplaints();
      expect(list.items.map((x) => x.id), contains(c.id));
      expect((await resident.complaints.getComplaint(c.id)).title, 'Live leak in kitchen');
    }, skip: skip);

    test('notices list, open and mark read', () async {
      final notices = await resident.notices.getNotices();
      expect(notices.items, isNotEmpty, reason: 'demo data seeds notices');
      final n = await resident.notices.getNotice(notices.items.first.id);
      await resident.notices.markRead(n.id);
    }, skip: skip);

    test('notifications list, unread count, mark read', () async {
      final page = await resident.notifications.getNotifications(size: 50);
      expect(page.items, isNotEmpty, reason: 'the visitor and delivery flows above notify the flat');
      await resident.notifications.markRead(page.items.first.id);
      await resident.notifications.markAllRead();
      expect(await resident.notifications.getUnreadCount(), 0);
      final prefs = await resident.notifications.getPreferences();
      await resident.notifications.updatePreferences(prefs);
    }, skip: skip);

    test('a resident cannot act as a guard', () async {
      await expectLater(
        resident.visitors.createRequest(NewVisitorRequest(
          name: 'Not allowed',
          mobile: _mobile(),
          typeCode: 'GUEST',
          flatId: flatId,
          purpose: 'x',
        )),
        throwsA(isA<AppException>()),
      );
      await expectLater(guard.guard.getDashboard(), completes);
      await expectLater(resident.guard.getDashboard(), throwsA(isA<AppException>()));
    }, skip: skip);
  });

}
