import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/theme/app_theme.dart';
import 'package:society_app/core/errors/app_exception.dart';
import 'package:society_app/core/widgets/app_button.dart';
import 'package:society_app/core/widgets/empty_state.dart';
import 'package:society_app/core/widgets/error_view.dart';
import 'package:society_app/core/widgets/inline_banner.dart';
import 'package:society_app/core/widgets/quick_action_tile.dart';
import 'package:society_app/core/widgets/stat_tile.dart';
import 'package:society_app/core/widgets/status_chip.dart';
import 'package:society_app/core/widgets/status_tone.dart';

Widget _host(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? AppTheme.light(),
      home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
    );

void main() {
  testWidgets('AppButton shows a spinner and ignores taps while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(AppButton(label: 'Save', isLoading: true, onPressed: () => taps++)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);

    await tester.pumpWidget(_host(AppButton(label: 'Save', onPressed: () => taps++)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    expect(taps, 1);
  });

  testWidgets('ErrorView shows the exception message and retries', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_host(ErrorView(error: const NetworkException(), onRetry: () => retries++)));
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text(const NetworkException().message), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  testWidgets('EmptyState renders its optional action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_host(EmptyState(
      icon: Icons.inbox_outlined,
      title: 'Nothing here',
      message: 'Come back later',
      actionLabel: 'Refresh',
      onAction: () => tapped = true,
    )));
    await tester.tap(find.text('Refresh'));
    expect(tapped, isTrue);
  });

  for (final (name, theme) in [('light', AppTheme.light()), ('dark', AppTheme.dark())]) {
    testWidgets('shared widgets render in the $name theme without overflow', (tester) async {
      await tester.pumpWidget(_host(
        theme: theme,
        Column(
          children: [
            const StatusChip(label: 'Awaiting approval', tone: StatusTone.warning),
            const InlineBanner(title: 'Heads up', message: 'Something to know', tone: StatusTone.info),
            QuickActionTile(icon: Icons.add, label: 'Invite Visitor', badgeCount: 3, onTap: () {}),
            QuickActionTile.large(icon: Icons.add, label: 'New Visitor Entry', subtitle: 'Register', onTap: () {}),
            const StatGrid(children: [
              StatTile(icon: Icons.people, value: '12', label: 'Visitors today'),
              StatTile(icon: Icons.login, value: '3', label: 'Inside now', tone: StatusTone.success),
            ]),
            AppButton.destructive(label: 'Delete', onPressed: () {}),
            const AppButton.outlined(label: 'Cancel', onPressed: null),
          ],
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Awaiting approval'), findsOneWidget);
    });
  }
}
