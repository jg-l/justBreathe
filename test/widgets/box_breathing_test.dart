import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/model/breathe_mode.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/pages_routes.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/box_breathe.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/settings_card.dart';

import '../helpers/recording_canvas.dart';
import '../helpers/test_app.dart';

/// The session timer refreshes its display every 10 ms
const Duration tick = Duration(milliseconds: 10);

/// The text of the countdown once it has ticked: `mm:ss` or `hh:mm:ss`
final Finder clockText = find.byWidgetPredicate(
  (widget) =>
      widget is Text && RegExp(r'^\d\d(:\d\d){1,2}$').hasMatch(widget.data ?? ''),
);

int parseClock(String text) =>
    text.split(':').map(int.parse).fold(0, (total, part) => total * 60 + part);

Future<void> toggleCard(WidgetTester tester, String title) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

List<String> rowLabels(WidgetTester tester) => tester
    .widgetList<SettingsCard>(find.byType(SettingsCard))
    .map((row) => (row.title as Text).data!)
    .toList();

Finder sideLengthMenu(String label) => find.descendant(
      of: find.widgetWithText(SettingsCard, label),
      matching: find.byType(DropdownButton<Duration>),
    );

List<String> menuTexts(WidgetTester tester, String label) => tester
    .widget<DropdownButton<Duration>>(sideLengthMenu(label))
    .items!
    .map((item) => (item.child as Text).data!)
    .toList();

/// Presses BEGIN on the open card and lets the session come on stage
Future<void> begin(WidgetTester tester) async {
  await tester.ensureVisible(find.text('BEGIN'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('BEGIN'));
  await tester.pump();
  await tester.pump();
}

/// Pumps the guide alone, in a box that is not square
Future<void> pumpGuide(
  WidgetTester tester,
  Duration side, {
  bool dark = false,
  Locale? locale,
}) {
  return pumpInApp(
    tester,
    Scaffold(
      body: Center(
        child: SizedBox(
          width: 300,
          height: 420,
          child: BoxBreathe(sideLength: side),
        ),
      ),
    ),
    state: AppState(isDarkMode: dark),
    locale: locale,
  );
}

/// The square the guide draws, in global coordinates
Rect squareOnScreen(WidgetTester tester) {
  final square = paintOf(tester, BoxBreathe).rects.single;
  final origin = tester.getTopLeft(customPaintOf(BoxBreathe));
  return square.rect.inflate(square.strokeWidth / 2).shift(origin);
}

String phaseLabel(WidgetTester tester) => tester
    .widget<Text>(
        find.descendant(of: find.byType(BoxBreathe), matching: find.byType(Text)))
    .data!;

void main() {
  group('box settings on the main screen', () {
    testWidgets('the Box card lists Duration, Side Length, Play Sounds, Zen '
        'Mode, in that order', (tester) async {
      await pumpInApp(tester, MainScreen());
      await toggleCard(tester, 'Box');

      expect(rowLabels(tester),
          ['Duration', 'Side Length', 'Play Sounds', 'Zen Mode']);
    });

    testWidgets('the Side Length menu offers 3 to 6 seconds, in order',
        (tester) async {
      await pumpInApp(tester, MainScreen());
      await toggleCard(tester, 'Box');

      expect(menuTexts(tester, 'Side Length'),
          ['3 seconds', '4 seconds', '5 seconds', '6 seconds']);
      expect(
        tester
            .widget<DropdownButton<Duration>>(sideLengthMenu('Side Length'))
            .items!
            .map((item) => item.value!.inSeconds),
        [3, 4, 5, 6],
      );
    });

    testWidgets('on a fresh app state it shows 4 seconds', (tester) async {
      await pumpInApp(tester, MainScreen());
      await toggleCard(tester, 'Box');

      expect(
        tester
            .widget<DropdownButton<Duration>>(sideLengthMenu('Side Length'))
            .value,
        const Duration(seconds: 4),
      );
      expect(
        find.descendant(
          of: find.widgetWithText(SettingsCard, 'Side Length'),
          matching: find.text('4 seconds'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('choosing 6 seconds sets the side length and nothing else',
        (tester) async {
      final container = await pumpInApp(
        tester,
        MainScreen(),
        state: AppState(
          duration: const Duration(minutes: 30),
          playSounds: true,
          isZenMode: true,
          isDarkMode: true,
        ),
      );
      await toggleCard(tester, 'Box');

      final current = find.descendant(
        of: find.widgetWithText(SettingsCard, 'Side Length'),
        matching: find.text('4 seconds'),
      );
      await tester.ensureVisible(current);
      await tester.pumpAndSettle();
      await tester.tap(current);
      await tester.pumpAndSettle();
      await tester.tap(find.text('6 seconds').last);
      await tester.pumpAndSettle();

      final state = container.read(appStateProvider);
      expect(state.sideLength, const Duration(seconds: 6));
      expect(state.duration, const Duration(minutes: 30));
      expect(state.playSounds, isTrue);
      expect(state.isZenMode, isTrue);
      expect(state.isDarkMode, isTrue);
    });

    testWidgets('the Free and Wim Hof cards keep exactly Duration, Play '
        'Sounds, Zen Mode', (tester) async {
      await pumpInApp(tester, MainScreen());

      for (final title in ['Free', 'Wim Hof']) {
        await toggleCard(tester, title);
        expect(rowLabels(tester), ['Duration', 'Play Sounds', 'Zen Mode'],
            reason: title);
        await toggleCard(tester, title);
      }
    });

    for (final locale in const [Locale('fr', 'FR'), Locale('fr', 'CA')]) {
      testWidgets('in $locale the row and its options are in French',
          (tester) async {
        await pumpInApp(tester, MainScreen(), locale: locale);
        await toggleCard(tester, 'Box');

        expect(rowLabels(tester)[1], 'Longueur du côté');
        expect(menuTexts(tester, 'Longueur du côté'),
            ['3 secondes', '4 secondes', '5 secondes', '6 secondes']);
      });
    }
  });

  group('which session BEGIN starts', () {
    for (final zen in [false, true]) {
      testWidgets('Box starts the box guide, without ring or petals '
          '(Zen Mode ${zen ? 'on' : 'off'})', (tester) async {
        await pumpInApp(tester, MainScreen(), state: AppState(isZenMode: zen));
        await toggleCard(tester, 'Box');
        await begin(tester);

        expect(find.byType(MeditationScreen), findsOneWidget);
        expect(find.byType(BoxBreathe), findsOneWidget);
        expect(find.byType(CountdownCircle), findsNothing);
        expect(find.byType(CupertinoBreathe), findsNothing);
      });
    }

    for (final title in ['Free', 'Wim Hof']) {
      testWidgets('$title starts a session without the box guide',
          (tester) async {
        await pumpInApp(tester, MainScreen());
        await toggleCard(tester, title);
        await begin(tester);

        expect(find.byType(MeditationScreen), findsOneWidget);
        expect(find.byType(CountdownCircle), findsOneWidget);
        expect(find.byType(BoxBreathe, skipOffstage: false), findsNothing);
      });
    }
  });

  for (final seconds in [3, 6]) {
    final s = Duration(seconds: seconds);

    group('the guide, s = $seconds', () {
      testWidgets('the square is centred in its area and lies inside it',
          (tester) async {
        await pumpGuide(tester, s);
        final area = tester.getRect(find.byType(BoxBreathe));
        final square = squareOnScreen(tester);

        expect(square.center.dx, moreOrLessEquals(area.center.dx, epsilon: 1e-6));
        expect(square.center.dy, moreOrLessEquals(area.center.dy, epsilon: 1e-6));
        expect(square.left, greaterThanOrEqualTo(area.left));
        expect(square.top, greaterThanOrEqualTo(area.top));
        expect(square.right, lessThanOrEqualTo(area.right));
        expect(square.bottom, lessThanOrEqualTo(area.bottom));
      });

      testWidgets('the marker goes clockwise from the bottom left corner at '
          'constant speed, and repeats without drift', (tester) async {
        await pumpGuide(tester, s);
        var now = Duration.zero;
        Future<void> at(Duration t) async {
          await tester.pump(t - now);
          now = t;
        }

        void expectMarker(Offset Function(Rect square) where, String what) {
          final canvas = paintOf(tester, BoxBreathe);
          final expected = where(canvas.rects.single.rect);
          final marker = canvas.circles.single.center;
          expect(marker.dx, moreOrLessEquals(expected.dx, epsilon: 1e-6),
              reason: '$what at $now');
          expect(marker.dy, moreOrLessEquals(expected.dy, epsilon: 1e-6),
              reason: '$what at $now');
        }

        Offset leftMiddle(Rect square) => Offset(square.left, square.center.dy);

        expectMarker((sq) => sq.bottomLeft, 'bottom left');
        await at(s ~/ 2);
        expectMarker(leftMiddle, 'middle of the left side');
        await at(s);
        expectMarker((sq) => sq.topLeft, 'top left');
        await at(s * 2);
        expectMarker((sq) => sq.topRight, 'top right');
        await at(s * 3);
        expectMarker((sq) => sq.bottomRight, 'bottom right');
        await at(s * 4);
        expectMarker((sq) => sq.bottomLeft, 'bottom left');
        await at(s * 4 * 20 + s ~/ 2);
        expectMarker(leftMiddle, 'middle of the left side, 20 boxes later');
      });

      for (final dark in [false, true]) {
        testWidgets('the marker takes colorScheme.secondary '
            '(${dark ? 'dark' : 'light'} mode)', (tester) async {
          await pumpGuide(tester, s, dark: dark);
          await tester.pump(s ~/ 3);

          final expected =
              (dark ? darkTheme : lightTheme).colorScheme.secondary;
          expect(
            paintOf(tester, BoxBreathe).circles.single.color.toARGB32(),
            expected.toARGB32(),
          );
        });
      }

      const labels = {
        'en': ['Breathe in', 'Hold', 'Breathe out'],
        'fr_FR': ['Inspirez', 'Retenez', 'Expirez'],
        'fr_CA': ['Inspirez', 'Retenez', 'Expirez'],
      };
      const locales = {
        'en': Locale('en'),
        'fr_FR': Locale('fr', 'FR'),
        'fr_CA': Locale('fr', 'CA'),
      };
      for (final name in labels.keys) {
        testWidgets('the label follows the phases ($name)', (tester) async {
          final [breatheIn, hold, breatheOut] = labels[name]!;
          await pumpGuide(tester, s, locale: locales[name]);
          var now = Duration.zero;
          final expected = <Duration, String>{
            Duration.zero: breatheIn,
            s - const Duration(milliseconds: 100): breatheIn,
            s: hold,
            s * 2: breatheOut,
            s * 3: hold,
            s * 4: breatheIn,
          };
          for (final MapEntry(key: t, value: label) in expected.entries) {
            await tester.pump(t - now);
            now = t;
            expect(phaseLabel(tester), label, reason: 'at $t');
          }
        });
      }
    });
  }

  group('box session clock and Zen Mode', () {
    testWidgets('with Zen Mode off the countdown shows below the square',
        (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(mode: BreatheMode.box),
        state: AppState(),
      );
      expect(find.text('Be at peace'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Be at peace')).dy,
          greaterThan(squareOnScreen(tester).bottom));

      await tester.pump(tick);
      expect(find.text('Be at peace'), findsNothing);
      expect(clockText, findsOneWidget);
      // a five minute session that has barely started
      expect(parseClock(tester.widget<Text>(clockText).data!),
          inInclusiveRange(4 * 60 + 55, 5 * 60));
      expect(tester.getTopLeft(clockText).dy,
          greaterThan(squareOnScreen(tester).bottom));
    });

    testWidgets('with Zen Mode on there is no countdown text at all',
        (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(mode: BreatheMode.box),
        state: AppState(isZenMode: true),
      );
      expect(find.byType(BoxBreathe), findsOneWidget);
      expect(find.text('Be at peace'), findsNothing);
      expect(clockText, findsNothing);

      for (var i = 0; i < 10; i++) {
        await tester.pump(tick);
      }
      expect(find.text('Be at peace'), findsNothing);
      expect(clockText, findsNothing);
    });
  });

  group('box session lifecycle', () {
    testWidgets('completes when the duration runs out partway through a box, '
        'ringing once at the start and once at the end', (tester) async {
      const duration = Duration(milliseconds: 600);
      final gong = GongCounter();
      await pumpInApp(
        tester,
        const MeditationScreen(mode: BreatheMode.box),
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      final sinceStart = Stopwatch()..start();
      expect(gong.count, 1);

      for (var i = 0; i < 10; i++) {
        await tester.pump(tick);
      }
      // still on the first side of a 4 s box
      expect(phaseLabel(tester), 'Breathe in');
      expect(gong.count, 1);

      while (sinceStart.elapsed < duration) {
        await letRealTimePass(tester, const Duration(milliseconds: 50));
      }
      await tester.pump(tick);
      expect(gong.count, 2);
      expect(find.byType(CompletionScreen, skipOffstage: false), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byType(CompletionScreen), findsOneWidget);
      expect(find.byType(BoxBreathe, skipOffstage: false), findsNothing);
      expect(gong.count, 2);
    });

    testWidgets('END returns to the main screen and never shows the '
        'completion screen', (tester) async {
      const duration = Duration(milliseconds: 800);
      final gong = GongCounter();
      await pumpInApp(
        tester,
        MainScreen(),
        state: AppState(duration: duration, playSounds: true),
        gong: gong,
      );
      await tester.pumpAndSettle();
      // pushed as BEGIN pushes it: a duration this short is not on the menu
      final sinceBegin = Stopwatch()..start();
      tester.state<NavigatorState>(find.byType(Navigator)).push(PageRoutes.fade(
          () => const MeditationScreen(mode: BreatheMode.box),
          milliseconds: 300));
      await tester.pump();
      await tester.pump();
      expect(find.byType(BoxBreathe), findsOneWidget);

      await tester.pump(tick);
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'END'))
          .onPressed!();
      if (sinceBegin.elapsed >= duration) {
        markTestSkipped('machine too slow: the session ended by itself');
        return;
      }
      await tester.pump();

      // the session is still mounted, fading out, when its time runs out
      await letRealTimePass(tester, duration);
      for (var i = 0; i < 20; i++) {
        await tester.pump(tick);
      }
      expect(find.byType(CompletionScreen, skipOffstage: false), findsNothing);

      await tester.pumpAndSettle();
      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(MeditationScreen, skipOffstage: false), findsNothing);
      expect(find.byType(CompletionScreen, skipOffstage: false), findsNothing);
      expect(gong.count, 1);
    });
  });
}
