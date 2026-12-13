import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/quotes.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/timer_countdown.dart';

import '../helpers/test_app.dart';

/// The timer refreshes its display every 10 ms
const Duration tick = Duration(milliseconds: 10);

/// A session short enough to be sat through in a test
const Duration shortSession = Duration(milliseconds: 40);

final Finder remainingTime = find.textContaining(RegExp(r'^[\d:]+$'));

/// The seconds left according to the countdown on screen
int secondsLeft(WidgetTester tester) {
  final parts = tester
      .widget<Text>(remainingTime)
      .data!
      .split(':')
      .map(int.parse)
      .toList()
      .reversed
      .toList();
  return parts[0] + parts[1] * 60 + (parts.length > 2 ? parts[2] * 3600 : 0);
}

/// Starts a session and waits until its time is up
Future<void> sitThroughSession(WidgetTester tester) async {
  await letRealTimePass(tester, shortSession * 2);
  await tester.pump(tick);
}

void main() {
  group('session timer', () {
    testWidgets('greets with a message until the first tick', (tester) async {
      await pumpInApp(tester, const MeditationScreen());

      expect(find.text('Be at peace'), findsOneWidget);
      expect(remainingTime, findsNothing);
    });

    testWidgets('counts down from the chosen duration', (tester) async {
      await pumpInApp(tester, const MeditationScreen());
      await tester.pump(tick);

      // Five minutes, minus the instant that has gone by since the start
      expect(find.text('04:59'), findsOneWidget);
      expect(find.text('Be at peace'), findsNothing);
    });

    testWidgets('shows the hours of the longer sessions', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: const Duration(minutes: 120)),
      );
      await tester.pump(tick);

      expect(find.text('01:59:59'), findsOneWidget);
    });

    testWidgets('follows real time, however many times it ticks',
        (tester) async {
      await pumpInApp(tester, const MeditationScreen());

      // A minute goes by on the test clock, in next to no real time: the
      // countdown must not have moved by more than a second
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(seconds: 6));
      }
      expect(secondsLeft(tester), greaterThanOrEqualTo(298));

      // A second and a bit of real time, seen by a single tick
      await letRealTimePass(tester, const Duration(milliseconds: 1100));
      await tester.pump(tick);
      expect(secondsLeft(tester), inInclusiveRange(290, 298));
    });

    testWidgets('shows the countdown inside the ring', (tester) async {
      await pumpInApp(tester, const MeditationScreen());
      await tester.pump(tick);

      expect(find.byType(CountdownCircle), findsOneWidget);
      expect(find.byType(CupertinoBreathe), findsNothing);
      expect(
        tester.widget<CountdownCircle>(find.byType(CountdownCircle)).duration,
        const Duration(minutes: 5),
      );
    });

    testWidgets('shows the breathing animation instead, in zen mode',
        (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(isZenMode: true),
      );
      await tester.pump(tick);

      expect(find.byType(CupertinoBreathe), findsOneWidget);
      expect(find.byType(CountdownCircle), findsNothing);
      expect(remainingTime, findsNothing);
    });

    testWidgets('passes the settings of the app on to the timer',
        (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(
          duration: const Duration(minutes: 20),
          isZenMode: true,
          playSounds: true,
        ),
      );

      final timer = tester.widget<TimerCountdown>(find.byType(TimerCountdown));
      expect(timer.duration, const Duration(minutes: 20));
      expect(timer.zenMode, isTrue);
      expect(timer.playSounds, isTrue);
    });
  });

  group('ending a session early', () {
    testWidgets('goes back to the main screen', (tester) async {
      await pumpInApp(tester, const MeditationScreen());
      await tester.pump(tick);

      await tester.tap(find.text('END'));
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(MeditationScreen), findsNothing);
      expect(find.byType(CompletionScreen), findsNothing);
    });

    testWidgets('works in zen mode too', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(isZenMode: true),
      );
      await tester.pump(tick);

      await tester.tap(find.text('END'));
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(CupertinoBreathe), findsNothing);
    });

    testWidgets('does not ring the closing gong', (tester) async {
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(playSounds: true),
        gong: gong,
      );
      await tester.pump(tick);

      await tester.tap(find.text('END'));
      await tester.pumpAndSettle();

      expect(gong.count, 1);
    });
  });

  group('completing a session', () {
    testWidgets('leads to the completion screen', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession),
      );

      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.byType(MeditationScreen), findsNothing);
      expect(find.byType(MainScreen), findsNothing);
    });

    testWidgets('does so in zen mode too', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession, isZenMode: true),
      );

      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.byType(CupertinoBreathe), findsNothing);
    });

    testWidgets('rewards with one of the quotes', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession),
      );

      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(CompletionScreen));
      final shown = tester
          .widget<CompletionScreen>(find.byType(CompletionScreen))
          .quote;
      final quotes = kDefaultQuotes(context);
      expect(quotes.map((quote) => quote.body), contains(shown.body));
      expect(find.text('“${shown.body}”'), findsOneWidget);
      expect(find.text(shown.author), findsOneWidget);
    });

    testWidgets('then goes home from the completion screen', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession),
      );
      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('HOME'));
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(CompletionScreen), findsNothing);
    });

    testWidgets('stops ticking once it is over', (tester) async {
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession, playSounds: true),
        gong: gong,
      );
      await sitThroughSession(tester);

      // Many more ticks while the completion screen fades in
      for (var i = 0; i < 20; i++) {
        await tester.pump(tick);
      }
      await tester.pumpAndSettle();

      expect(gong.count, 2);
      expect(find.byType(CompletionScreen), findsOneWidget);
    });
  });

  group('gong', () {
    testWidgets('rings when the session begins', (tester) async {
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(playSounds: true),
        gong: gong,
      );

      expect(gong.count, 1);

      await tester.pump(tick);
      expect(gong.count, 1);
    });

    testWidgets('rings again when the session completes', (tester) async {
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession, playSounds: true),
        gong: gong,
      );

      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      expect(gong.count, 2);
    });

    testWidgets('stays silent when sounds are off', (tester) async {
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(),
        state: AppState(duration: shortSession),
        gong: gong,
      );

      await sitThroughSession(tester);
      await tester.pumpAndSettle();

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(gong.count, 0);
    });
  });
}
