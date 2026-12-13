// Held-out: the session timer (HEAD:lib/widgets/timer_countdown.dart).
//
// The widget measures time with a real Stopwatch. These tests bracket it
// between two stopwatches of their own, one started before the session and
// one after, so that every assertion about "how much time is left" holds on
// a machine of any speed:
//
//     inner.elapsed <= session.elapsed <= outer.elapsed
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/utils/extensions.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/timer_countdown.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

class Bracket {
  Bracket() : outer = Stopwatch()..start();
  final Stopwatch outer;
  final Stopwatch inner = Stopwatch();
}

/// Opens the app on its main screen and starts a session over it.
Future<Bracket> startSession(
  WidgetTester tester, {
  required AppState state,
  Gong? gong,
  void Function(ProviderContainer container)? onContainer,
}) async {
  final container = await pumpApp(tester, state: state, gong: gong);
  onContainer?.call(container);
  await tester.pumpAndSettle();
  final bracket = Bracket();
  await pushSession(tester);
  bracket.inner.start();
  return bracket;
}

VoidCallback endButtonAction(WidgetTester tester) {
  return tester
      .widget<TextButton>(find.widgetWithText(TextButton, 'END'))
      .onPressed!;
}

double fadeOf(WidgetTester tester, Type screen) {
  return tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(screen),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;
}

void main() {
  group('held-out session timer: display', () {
    testWidgets('shows "Be at peace" until the first 10 ms tick, not before',
        (tester) async {
      await startSession(tester, state: AppState());

      expect(find.text('Be at peace'), findsOneWidget);
      expect(clockText, findsNothing);

      // 9 ms on the timer's clock: no tick yet
      await tester.pump(const Duration(milliseconds: 9));
      expect(find.text('Be at peace'), findsOneWidget);

      // the 10th millisecond brings the first tick
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('Be at peace'), findsNothing);
      expect(clockText, findsOneWidget);
    });

    testWidgets('the greeting is not translated (hard-coded in the original)',
        (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await startSession(tester, state: AppState());

      expect(find.text('Be at peace'), findsOneWidget);
      expect(find.text('TERMINER'), findsOneWidget);
    });

    testWidgets('shows duration minus real elapsed time, to the second',
        (tester) async {
      const duration = Duration(minutes: 10);
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration),
      );

      Future<void> checkOneTick() async {
        final lo = bracket.inner.elapsed;
        await tester.pump(tick);
        final hi = bracket.outer.elapsed;
        final shown = parseClock(tester.widget<Text>(clockText).data!);
        // Truncation is monotonic: the text must lie between the texts of
        // the two bounds on the session's own elapsed time
        expect(
          shown,
          inInclusiveRange(
            parseClock((duration - hi).clockFmt()),
            parseClock((duration - lo).clockFmt()),
          ),
        );
      }

      await checkOneTick();
      await realTime(tester, const Duration(milliseconds: 1250));
      await checkOneTick();
      await realTime(tester, const Duration(milliseconds: 900));
      await checkOneTick();
      // by now at least 2.15 s have really gone by
      expect(parseClock(tester.widget<Text>(clockText).data!),
          lessThanOrEqualTo(597));
    });

    testWidgets('only moves on ticks: real time alone does not repaint it',
        (tester) async {
      await startSession(tester, state: AppState());
      await tester.pump(tick);
      final before = tester.widget<Text>(clockText).data;

      await realTime(tester, const Duration(milliseconds: 1100));
      await tester.pump(Duration.zero);
      expect(tester.widget<Text>(clockText).data, before);

      await tester.pump(tick);
      expect(tester.widget<Text>(clockText).data, isNot(before));
    });

    testWidgets('ignores the test clock entirely: an hour of ticks changes '
        'nothing', (tester) async {
      final bracket = await startSession(tester, state: AppState());

      await tester.pump(const Duration(hours: 1));
      final hi = bracket.outer.elapsed;

      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(
        parseClock(tester.widget<Text>(clockText).data!),
        greaterThanOrEqualTo(
          parseClock((const Duration(minutes: 5) - hi).clockFmt()),
        ),
      );
    });

    testWidgets('a one hour session starts on 59:59, without hours',
        (tester) async {
      final bracket = await startSession(
        tester,
        state: AppState(duration: const Duration(minutes: 60)),
      );
      await tester.pump(tick);

      if (bracket.outer.elapsed >= const Duration(seconds: 1)) {
        markTestSkipped('machine too slow for a to-the-second assertion');
        return;
      }
      expect(find.text('59:59'), findsOneWidget);
    });

    testWidgets('uses the 32 px timer style of the theme', (tester) async {
      await startSession(tester, state: AppState());
      await tester.pump(tick);

      final context = tester.element(clockText);
      final style = DefaultTextStyle.of(context)
          .style
          .merge(tester.widget<Text>(clockText).style);
      // HEAD theme.dart: bodyText1 = varelaRound(fontSize: 32, color: bgDark)
      expect(style.fontSize, 32.0);
      expect(style.color!.toARGB32(), 0xFF111015);
      expect(style.fontFamily, contains('Varela'));
    });

    testWidgets('the countdown sits in the middle of the ring',
        (tester) async {
      await startSession(tester, state: AppState());
      await tester.pump(tick);

      final ring = tester.getRect(paintOfType(CountdownCircle));
      final text = tester.getRect(clockText);
      expect(text.center.dx, moreOrLessEquals(ring.center.dx, epsilon: 0.5));
      expect(text.center.dy, moreOrLessEquals(ring.center.dy, epsilon: 0.5));
    });

    testWidgets('zen mode shows neither greeting nor countdown, before or '
        'after the first tick', (tester) async {
      await startSession(tester, state: AppState(isZenMode: true));

      expect(find.text('Be at peace'), findsNothing);
      expect(find.byType(CupertinoBreathe), findsOneWidget);

      await tester.pump(tick);
      expect(find.text('Be at peace'), findsNothing);
      expect(clockText, findsNothing);
      expect(find.byType(CountdownCircle), findsNothing);
      expect(find.text('END'), findsOneWidget);
    });

    testWidgets('the ring is told the session duration', (tester) async {
      await startSession(
        tester,
        state: AppState(duration: const Duration(minutes: 45)),
      );

      expect(
        tester.widget<CountdownCircle>(find.byType(CountdownCircle)).duration,
        const Duration(minutes: 45),
      );
    });
  });

  group('held-out session timer: completion', () {
    const duration = Duration(milliseconds: 600);

    testWidgets('does not complete before the time is really up, even while '
        'the display already reads 00:00', (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );

      // Dozens of ticks, in (almost) no real time
      for (var i = 0; i < 30; i++) {
        await tester.pump(tick);
      }
      if (bracket.outer.elapsed >= duration) {
        markTestSkipped('machine too slow: the session is legitimately over');
        return;
      }
      expect(find.text('00:00'), findsOneWidget);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(gong.count, 1);
    });

    testWidgets('completes on the first tick after the time is up, rings '
        'once more and fades the completion screen in over 800 ms',
        (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      expect(gong.count, 1);

      // Wait until the session has certainly run for its whole duration
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }
      // Real time alone does nothing: completion happens on a tick
      await tester.pump(Duration.zero);
      expect(gong.count, 1);
      expect(find.byType(CompletionScreen), findsNothing);

      await tester.pump(tick);
      expect(gong.count, 2);
      // (a freshly pushed route spends its first frame offstage)
      expect(find.byType(CompletionScreen, skipOffstage: false), findsOneWidget);
      await tester.pump();
      expect(find.byType(CompletionScreen), findsOneWidget);
      // pushReplacement: the session stays underneath while the fade runs
      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(fadeOf(tester, CompletionScreen), 0.0);

      // PageRoutes.fade(milliseconds: 800) with Curves.easeInQuart
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        fadeOf(tester, CompletionScreen),
        moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6),
      );
      expect(find.byType(MeditationScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 399));
      expect(find.byType(MeditationScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1));
      expect(fadeOf(tester, CompletionScreen), 1.0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.byType(MeditationScreen, skipOffstage: false), findsNothing);
      expect(find.byType(TimerCountdown, skipOffstage: false), findsNothing);

      // No third gong, whatever happens next
      await realTime(tester, const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      expect(gong.count, 2);
    });

    testWidgets('completes exactly once: the ticks that follow do nothing',
        (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }

      await tester.pump(tick);
      await tester.pump();
      final shown =
          tester.widget<CompletionScreen>(find.byType(CompletionScreen)).quote;

      // The old session is still mounted for 800 ms: its timer must be dead
      for (var i = 0; i < 50; i++) {
        await tester.pump(tick);
      }
      expect(gong.count, 2);
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(
        tester.widget<CompletionScreen>(find.byType(CompletionScreen)).quote,
        same(shown),
      );
    });

    testWidgets('END is dead once the session has completed', (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }
      await tester.pump(tick);
      await tester.pump();
      expect(find.byType(CompletionScreen), findsOneWidget);

      // stop() returns early when the stopwatch is no longer running
      endButtonAction(tester)();
      await tester.pumpAndSettle();

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.byType(MeditationScreen, skipOffstage: false), findsNothing);
      // only the main screen the session was started from, underneath
      expect(find.byType(MainScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(MainScreen), findsNothing);
      expect(gong.count, 2);
    });

    testWidgets('a silent session completes without any gong', (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration),
        gong: gong,
      );
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }
      await tester.pump(tick);
      await tester.pumpAndSettle();

      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(gong.count, 0);
    });

    testWidgets('a zen session completes the same way, gongs included',
        (tester) async {
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true, isZenMode: true),
        gong: gong,
      );
      expect(gong.count, 1);
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }
      await tester.pump(tick);

      expect(gong.count, 2);
      expect(find.byType(CompletionScreen, skipOffstage: false), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.byType(CupertinoBreathe, skipOffstage: false), findsNothing);
    });

    testWidgets('the completion screen replaces the session: going back '
        'from it does not return to the timer', (tester) async {
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration),
      );
      while (bracket.inner.elapsed < duration) {
        await realTime(tester, const Duration(milliseconds: 50));
      }
      await tester.pump(tick);
      await tester.pumpAndSettle();

      // Original stack: [MainScreen, CompletionScreen]
      navigatorOf(tester).pop();
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(MeditationScreen), findsNothing);
      expect(find.byType(CompletionScreen), findsNothing);
    });
  });

  group('held-out session timer: cancelling', () {
    testWidgets('END fades the main screen in over 450 ms, without its '
        'launch animation, and replaces the session', (tester) async {
      final gong = Gong();
      await startSession(
        tester,
        state: AppState(playSounds: true),
        gong: gong,
      );
      await finishTransition(tester, 300);
      expect(find.byType(MainScreen), findsNothing); // covered by the session
      final launched = tester.state(find.byType(MainScreen, skipOffstage: false));

      await tester.tap(find.text('END'));
      await tester.pump();
      final mains = find.byType(MainScreen, skipOffstage: false);
      expect(mains, findsNWidgets(2));
      final fresh =
          tester.stateList(mains).singleWhere((state) => state != launched);
      expect((fresh.widget as MainScreen).startingAnimation, isFalse);
      double fade() => tester
          .widget<FadeTransition>(find
              .ancestor(
                of: find.byWidget(fresh.widget, skipOffstage: false),
                matching: find.byType(FadeTransition, skipOffstage: false),
              )
              .first)
          .opacity
          .value;
      expect(fade(), 0.0);

      // PageRoutes.fade(milliseconds: 450) with Curves.easeInQuart
      await tester.pump(const Duration(milliseconds: 225));
      expect(
        fade(),
        moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6),
      );
      expect(find.byType(MeditationScreen), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 225));
      expect(fade(), 1.0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(find.byType(MeditationScreen, skipOffstage: false), findsNothing);
      // MainScreen(startingAnimation: false) is in place from the start
      expect(
        tester.getTopLeft(find.byWidget(fresh.widget)),
        Offset.zero,
      );
      expect(gong.count, 1);
      await tester.pumpAndSettle();
      expect(find.byType(MainScreen), findsOneWidget);
      expect(tester.state(find.byType(MainScreen)), same(fresh));
    });

    testWidgets('a cancelled session never completes afterwards',
        (tester) async {
      const duration = Duration(milliseconds: 500);
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      await tester.pump(tick);
      endButtonAction(tester)();
      if (bracket.outer.elapsed >= duration) {
        markTestSkipped('machine too slow: the session ended by itself');
        return;
      }
      await tester.pump();

      // The session is still mounted (450 ms fade) when its time runs out
      await realTime(tester, duration);
      for (var i = 0; i < 20; i++) {
        await tester.pump(tick);
      }
      expect(find.byType(CompletionScreen), findsNothing);
      expect(gong.count, 1);

      await tester.pumpAndSettle();
      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(CompletionScreen), findsNothing);
      expect(gong.count, 1);
    });

    testWidgets('pressing END twice navigates once', (tester) async {
      await startSession(tester, state: AppState());
      await tester.pump(tick);
      final end = endButtonAction(tester);

      end();
      await tester.pump();
      final mains = find.byType(MainScreen, skipOffstage: false);
      // the one the session was started from, and the one END brought
      final afterFirst = tester.stateList(mains).toList();
      expect(afterFirst, hasLength(2));

      end();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(tester.stateList(mains).toList(), afterFirst);
    });

    testWidgets('the display freezes the moment END is pressed',
        (tester) async {
      await startSession(tester, state: AppState());
      await tester.pump(tick);
      await realTime(tester, const Duration(milliseconds: 1100));

      // No tick since the wait: END cancels the timer before the next one
      final before = tester.widget<Text>(clockText).data;
      endButtonAction(tester)();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.widget<Text>(clockText).data, before);
      await tester.pumpAndSettle();
    });

    testWidgets('leaving the screen any other way (back) disposes the timer '
        'silently', (tester) async {
      const duration = Duration(milliseconds: 500);
      final gong = Gong();
      final bracket = await startSession(
        tester,
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      await tester.pump(tick);

      navigatorOf(tester).pop();
      await tester.pump();
      // PageRouteBuilder's default reverse transition lasts 300 ms
      await finishTransition(tester, 300);
      await tester.pump();
      if (bracket.outer.elapsed >= duration) {
        markTestSkipped('machine too slow: the session ended by itself');
        return;
      }
      expect(find.byType(TimerCountdown, skipOffstage: false), findsNothing);

      await realTime(tester, duration);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CompletionScreen), findsNothing);
      expect(find.byType(MainScreen), findsOneWidget);
      expect(gong.count, 1);
      // A timer left running would also fail this test when it ends
    });
  });

  group('held-out session timer: the gong', () {
    testWidgets('rings once, at the very start, before any tick',
        (tester) async {
      final gong = Gong();
      await startSession(
        tester,
        state: AppState(playSounds: true),
        gong: gong,
      );
      expect(gong.count, 1);

      await tester.pump(const Duration(seconds: 30));
      expect(gong.count, 1);
    });

    testWidgets('does not ring when the theme changes mid-session',
        (tester) async {
      final gong = Gong();
      late ProviderContainer container;
      await startSession(
        tester,
        state: AppState(playSounds: true),
        gong: gong,
        onContainer: (c) => container = c,
      );
      await finishTransition(tester, 300);

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pump(const Duration(milliseconds: 500));

      expect(container.read(appStateProvider).isDarkMode, isTrue);
      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(gong.count, 1);
    });

    testWidgets('never rings with sounds off: start, ticks, END',
        (tester) async {
      final gong = Gong();
      await startSession(tester, state: AppState(), gong: gong);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('END'));
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(gong.count, 0);
    });

    test('TimerCountdown is silent and shows the ring unless told otherwise',
        () {
      // The original constructor left both flags unset; the screen always
      // passes them. The migrated defaults must be the "off" values.
      final timer = TimerCountdown(const Duration(minutes: 1));
      expect(timer.playSounds, isFalse);
      expect(timer.zenMode, isFalse);
    });
  });
}
