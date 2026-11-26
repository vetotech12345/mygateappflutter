import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_router.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/core/widgets/layout.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/features/pets/domain/pet.dart';
import 'package:society_app/features/service_visit/domain/service_category.dart';
import 'package:society_app/features/visitors/domain/visitor.dart';

import '../helpers/test_harness.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls a form until a field below the fold is built.
Future<void> scrollFormTo(WidgetTester tester, Finder finder) async {
  final form = find.descendant(of: find.byType(FormScaffoldBody), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, 150, scrollable: form);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('resident books a plumber and gets an invite code', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    await tapVisible(tester, find.byKey(const ValueKey('quick-view-more')));
    await tapVisible(tester, find.byKey(const ValueKey('service-Service Visit')));
    expect(find.text('No visits expected'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('new-service-visit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plumber'));
    await tester.enterText(find.byKey(const ValueKey('service-name')), 'Ramesh Kumar');
    await tester.enterText(find.byKey(const ValueKey('service-mobile')), '9811000011');
    await tester.enterText(find.byKey(const ValueKey('service-company')), 'UrbanFix');
    await tapVisible(tester, find.byKey(const ValueKey('book-service-visit')));

    final visit = container.backend.visitors.first;
    expect(visit.typeCode, serviceVisitorType);
    expect(visit.purpose, 'Plumber · UrbanFix');
    expect(visit.status, VisitorStatus.preApproved);
    expect(find.text('Visitor details'), findsOneWidget, reason: 'opens the invite with its code');
    expect(find.text('Invite code'), findsOneWidget);
  });

  testWidgets('resident adds a pet and removes it again', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentPets).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Bruno'), findsOneWidget);
    expect(find.textContaining('Vaccinated till'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add-pet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('save-pet')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('pet-name')), 'Misty');
    await tester.tap(find.text('Cat'));
    await tester.enterText(find.byKey(const ValueKey('pet-breed')), 'Persian');
    await tapVisible(tester, find.byKey(const ValueKey('save-pet')));
    expect(find.text('Misty added to your flat.'), findsOneWidget);
    final misty = container.backend.pets['flat_A_1204']!.last;
    expect(misty.species, PetSpecies.cat);
    expect(find.text('Persian · Cat'), findsOneWidget);
    expect(find.text('Vaccination not added'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tapVisible(tester, find.byKey(ValueKey('pet-${misty.id}')));
    await tester.tap(find.byKey(const ValueKey('remove-pet')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(container.backend.pets['flat_A_1204']!.map((p) => p.name), ['Bruno']);
  });

  testWidgets('directory shows society numbers and lets a resident share their number', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentDirectory).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Main Gate security'), findsOneWidget);
    expect(find.text('National emergency'), findsOneWidget);

    await tester.tap(find.text('Residents'));
    await tester.pumpAndSettle();
    expect(find.text('You'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('directory-show-number')));
    await tester.pumpAndSettle();
    expect(container.backend.directoryShowMobile[residentId], isTrue);
    expect(find.text('Tower A, Flat 1204 · +91 98765 43210'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).last, 'Kulkarni');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Sanjay Kulkarni'), findsOneWidget);
    expect(find.text('Neha Kulkarni'), findsOneWidget);
    expect(find.text('Aarav Mehta'), findsNothing);
  });

  testWidgets('help answers questions and sends feedback', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentHelp).ignore();
    await tester.pumpAndSettle();

    await tester.tap(find.text('When should I use SOS?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Only in a real emergency'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'gate pass');
    await tester.pumpAndSettle();
    expect(find.text('What is a gate pass?'), findsOneWidget);
    expect(find.text('When should I use SOS?'), findsNothing);
    await tester.enterText(find.byType(EditableText).first, '');
    await tester.pumpAndSettle();

    // "Still need help?" is at the bottom of the list.
    await tester.scrollUntilVisible(find.byKey(const ValueKey('send-feedback')), 300, scrollable: find.byType(Scrollable).first);
    await tapVisible(tester, find.byKey(const ValueKey('send-feedback')));
    await tester.enterText(find.byKey(const ValueKey('feedback-message')), 'Love the SOS button, please add Hindi.');
    await tester.tap(find.byKey(const ValueKey('submit-feedback')));
    await tester.pumpAndSettle();
    expect(container.backend.feedback.single.message, 'Love the SOS button, please add Hindi.');
    expect(find.text('Thanks! Your feedback was sent to the SafeGate team.'), findsOneWidget);
  });

  testWidgets('resident votes in a poll, sees results and starts a new one', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentPolls).ignore();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Which day suits you for the monthly clean-up drive?'));
    await tester.pumpAndSettle();
    expect(find.text('Results appear after you vote.'), findsOneWidget);
    await tester.tap(find.text('Sunday morning'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('submit-vote')));
    await tester.pumpAndSettle();
    expect(container.backend.pollVotes['poll_2']?[residentId], 'poll_2_b');
    expect(find.text('27 votes'), findsOneWidget);
    expect(find.text('56%'), findsOneWidget, reason: '15 of 27');
    expect(find.byKey(const ValueKey('change-vote')), findsOneWidget);
    // Let the "Thanks for voting" snackbar go; it covers bottom buttons.
    await tester.pumpAndSettle(const Duration(seconds: 5));

    container.read(routerProvider).push(AppRoutes.residentNewPoll).ignore();
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('poll-question')), 'Should we start a weekly farmers market?');
    await tester.enterText(find.byKey(const ValueKey('poll-option-0')), 'Yes');
    await tester.enterText(find.byKey(const ValueKey('poll-option-1')), 'No');
    await tapVisible(tester, find.byKey(const ValueKey('create-poll')));
    expect(container.backend.polls.first.question, 'Should we start a weekly farmers market?');
    expect(container.backend.notificationsFor('usr_res_new').first.type, NotificationType.poll);
    expect(find.byKey(const ValueKey('close-poll')), findsOneWidget, reason: 'the creator can close it');
  });

  testWidgets('resident RSVPs to an event and plans a new one', (tester) async {
    final container = await pumpApp(tester, storage: storageSignedInAs(residentId));
    container.read(routerProvider).push(AppRoutes.residentEvent('evt_1')).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Diwali celebration at the clubhouse'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('rsvp-going')));
    await tapVisible(tester, find.byKey(const ValueKey('rsvp-more')));
    expect(container.backend.eventRsvps['evt_1']?[residentId], 2);
    expect(find.text('48 people'), findsOneWidget);
    // Let the RSVP snackbar go; it covers bottom buttons.
    await tester.pumpAndSettle(const Duration(seconds: 5));

    container.read(routerProvider).push(AppRoutes.residentNewEvent).ignore();
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('event-title')), 'Christmas carol evening');
    await scrollFormTo(tester, find.byKey(const ValueKey('event-venue')));
    await tester.enterText(find.byKey(const ValueKey('event-venue')), 'Clubhouse lawn');
    await tapVisible(tester, find.byKey(const ValueKey('create-event')));
    final event = container.backend.events.first;
    expect(event.title, 'Christmas carol evening');
    expect(find.text('Event created. Residents have been notified.'), findsOneWidget);
    expect(find.byKey(const ValueKey('cancel-event')), findsOneWidget, reason: 'the organizer can cancel it');
  });
}
