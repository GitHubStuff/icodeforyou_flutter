// packages/crash_screen/test/src/crash_screen_test.dart

import 'package:crash_screen/crash_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _kLauncherLabel = 'Launch crash';
const _kReportLabel = 'Report';
const _kResumeLabel = 'Resume';
const _kTitle = 'Something went wrong';

void main() {
  final error = StateError('boom');
  final stackTrace = StackTrace.fromString('#0 main (main.dart:1:1)');

  /// Pumps an app whose first page pushes [CrashScreen] by its route name,
  /// so there is always a page underneath that a back action could reveal.
  Future<void> pushCrashScreen(
    WidgetTester tester, {
    StackTrace? stackTrace,
    VoidCallback? onResume,
    VoidCallback? onReport,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          CrashScreen.route: (_) => CrashScreen(
            error: error,
            stackTrace: stackTrace,
            onResume: onResume,
            onReport: onReport,
          ),
        },
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).pushNamed(CrashScreen.route),
            child: const Text(_kLauncherLabel),
          ),
        ),
      ),
    );
    await tester.tap(find.text(_kLauncherLabel));
    await tester.pumpAndSettle();
    expect(find.byType(CrashScreen), findsOneWidget);
  }

  String? reportText(WidgetTester tester) =>
      tester.widget<SelectableText>(find.byType(SelectableText)).data;

  group('CrashScreen', () {
    test('route is the registered screen name', () {
      expect(CrashScreen.route, '/crash_screen');
    });

    group('content', () {
      testWidgets('shows the title and an error-colored icon', (tester) async {
        await pushCrashScreen(tester);

        final theme = Theme.of(tester.element(find.text(_kTitle)));
        final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline));

        expect(find.text(_kTitle), findsOneWidget);
        expect(icon.color, theme.colorScheme.error);
      });

      testWidgets('shows only the error without a stack trace', (tester) async {
        await pushCrashScreen(tester);

        expect(reportText(tester), '$error');
      });

      testWidgets('appends the stack trace when provided', (tester) async {
        await pushCrashScreen(tester, stackTrace: stackTrace);

        expect(reportText(tester), '$error\n\n$stackTrace');
      });

      testWidgets('scrolls a long stack trace without overflowing', (
        tester,
      ) async {
        final longStackTrace = StackTrace.fromString(
          List.generate(200, (index) => '#$index frame').join('\n'),
        );
        await pushCrashScreen(
          tester,
          stackTrace: longStackTrace,
          onResume: () {},
          onReport: () {},
        );
        final before = tester.getTopLeft(find.byType(SelectableText)).dy;

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();

        final after = tester.getTopLeft(find.byType(SelectableText)).dy;
        expect(after, lessThan(before));
        expect(tester.takeException(), isNull);
        expect(find.text(_kReportLabel).hitTestable(), findsOneWidget);
        expect(find.text(_kResumeLabel).hitTestable(), findsOneWidget);
      });
    });

    group('buttons', () {
      testWidgets('are hidden when both callbacks are null', (tester) async {
        await pushCrashScreen(tester);

        expect(find.text(_kReportLabel), findsNothing);
        expect(find.text(_kResumeLabel), findsNothing);
      });

      testWidgets('shows only Report and calls onReport', (tester) async {
        var reports = 0;
        await pushCrashScreen(tester, onReport: () => reports++);

        expect(find.byIcon(Icons.bug_report_outlined), findsOneWidget);
        expect(find.text(_kResumeLabel), findsNothing);

        await tester.tap(find.text(_kReportLabel));
        await tester.pumpAndSettle();

        expect(reports, 1);
        expect(find.byType(CrashScreen), findsOneWidget);
      });

      testWidgets('shows only Resume and calls onResume', (tester) async {
        var resumes = 0;
        await pushCrashScreen(tester, onResume: () => resumes++);

        expect(find.byIcon(Icons.refresh), findsOneWidget);
        expect(find.text(_kReportLabel), findsNothing);

        await tester.tap(find.text(_kResumeLabel));
        await tester.pumpAndSettle();

        expect(resumes, 1);
      });

      testWidgets('places Report above Resume when both are shown', (
        tester,
      ) async {
        await pushCrashScreen(tester, onResume: () {}, onReport: () {});

        final reportY = tester.getCenter(find.text(_kReportLabel)).dy;
        final resumeY = tester.getCenter(find.text(_kResumeLabel)).dy;

        expect(reportY, lessThan(resumeY));
      });
    });

    group('navigation', () {
      testWidgets('blocks the system back button', (tester) async {
        await pushCrashScreen(tester);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byType(CrashScreen), findsOneWidget);
        expect(find.text(_kLauncherLabel), findsNothing);
      });

      testWidgets(
        'blocks the iOS edge-swipe back gesture',
        (tester) async {
          await pushCrashScreen(tester);

          await tester.dragFrom(const Offset(5, 300), const Offset(600, 0));
          await tester.pumpAndSettle();

          expect(find.byType(CrashScreen), findsOneWidget);
          expect(find.text(_kLauncherLabel), findsNothing);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );

      testWidgets('onResume can replace the broken navigation stack', (
        tester,
      ) async {
        const homeLabel = 'Fresh home';
        await pushCrashScreen(
          tester,
          onResume: () => tester
              .state<NavigatorState>(find.byType(Navigator))
              .pushAndRemoveUntil<void>(
                MaterialPageRoute(builder: (_) => const Text(homeLabel)),
                (_) => false,
              ),
        );

        await tester.tap(find.text(_kResumeLabel));
        await tester.pumpAndSettle();

        expect(find.text(homeLabel), findsOneWidget);
        expect(find.byType(CrashScreen, skipOffstage: false), findsNothing);
      });
    });
  });
}
