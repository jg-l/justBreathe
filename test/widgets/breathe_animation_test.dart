import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';

import '../helpers/recording_canvas.dart';
import '../helpers/test_app.dart';

/// How long breathing in takes, breathing out takes just as long
const Duration breath = Duration(seconds: 3);

/// The animation is painted on a 300 x 400 canvas in these tests
const Size canvasSize = Size(300, 400);
const Offset canvasCenter = Offset(150, 200);

/// The radius of a petal once fully breathed in: a quarter of the width
const double fullRadius = 75;

Future<void> pumpBreathe(WidgetTester tester, {bool darkMode = false}) async {
  await pumpInApp(
    tester,
    Scaffold(
      body: Center(
        child: SizedBox.fromSize(size: canvasSize, child: CupertinoBreathe()),
      ),
    ),
    state: AppState(isDarkMode: darkMode),
  );
}

void main() {
  group('breathing animation', () {
    testWidgets('fills the 3:4 canvas it is given', (tester) async {
      await pumpBreathe(tester);

      expect(tester.getSize(customPaintOf(CupertinoBreathe)), canvasSize);
    });

    testWidgets('is made of six petals of the same size', (tester) async {
      await pumpBreathe(tester);
      await tester.pump(breath);

      final petals = paintOf(tester, CupertinoBreathe).circles;

      expect(petals, hasLength(6));
      for (final petal in petals) {
        expect(petal.radius, moreOrLessEquals(fullRadius));
      }
    });

    testWidgets('starts fully breathed out, as a single point', (tester) async {
      await pumpBreathe(tester);

      final petals = paintOf(tester, CupertinoBreathe).circles;

      expect(petals, hasLength(6));
      for (final petal in petals) {
        expect(petal.radius, 0.0);
        expect(petal.center, canvasCenter);
      }
    });

    testWidgets('opens into a flower around the centre when breathed in',
        (tester) async {
      await pumpBreathe(tester);
      await tester.pump(breath);

      final petals = paintOf(tester, CupertinoBreathe).circles;

      // The petals are spread evenly, 60° apart, and the flower has turned
      // three quarters of a turn while opening: the first petal ends up
      // straight to the left of the centre
      const distance = fullRadius * 0.985;
      for (var i = 0; i < 6; i++) {
        final angle = math.pi * 1.5 + i * math.pi / 3;
        final expected =
            canvasCenter + Offset(math.sin(angle), math.cos(angle)) * distance;
        expect(petals[i].center.dx, moreOrLessEquals(expected.dx));
        expect(petals[i].center.dy, moreOrLessEquals(expected.dy));
      }
      expect(petals.first.center.dx, moreOrLessEquals(150 - distance));
      expect(petals.first.center.dy, moreOrLessEquals(200));
    });

    testWidgets('breathes in for 3 seconds, then out for 3 seconds',
        (tester) async {
      double radius() => paintOf(tester, CupertinoBreathe).circles.first.radius;

      await pumpBreathe(tester);
      expect(radius(), 0.0);

      // Breathing in is fast at first, then eases out
      await tester.pump(breath ~/ 2);
      final halfwayIn = radius();
      expect(
        halfwayIn,
        moreOrLessEquals(fullRadius * Curves.easeOutQuart.transform(0.5)),
      );

      await tester.pump(breath ~/ 2);
      expect(radius(), moreOrLessEquals(fullRadius));

      // Breathing out retraces the same path
      await tester.pump(breath ~/ 2);
      expect(radius(), moreOrLessEquals(halfwayIn));

      await tester.pump(breath ~/ 2);
      expect(radius(), moreOrLessEquals(0.0));
    });

    testWidgets('keeps breathing, cycle after cycle', (tester) async {
      double radius() => paintOf(tester, CupertinoBreathe).circles.first.radius;

      await pumpBreathe(tester);
      await tester.pump(breath);
      final firstBreathIn = radius();

      // 20 full cycles later
      await tester.pump(breath * 2 * 20);
      expect(radius(), moreOrLessEquals(firstBreathIn));

      await tester.pump(breath);
      expect(radius(), moreOrLessEquals(0.0));
    });

    testWidgets('grows without ever exceeding its full size', (tester) async {
      await pumpBreathe(tester);

      var previous = 0.0;
      for (var i = 0; i < 30; i++) {
        await tester.pump(breath ~/ 30);
        final radius = paintOf(tester, CupertinoBreathe).circles.first.radius;
        expect(radius, greaterThanOrEqualTo(previous));
        expect(radius, lessThanOrEqualTo(fullRadius + 0.001));
        previous = radius;
      }
    });

    testWidgets('glows in the accent colour in dark mode', (tester) async {
      await pumpBreathe(tester, darkMode: true);

      for (final petal in paintOf(tester, CupertinoBreathe).circles) {
        expect(petal.color.toARGB32(), accent.toARGB32());
        expect(petal.blendMode, BlendMode.screen);
      }
    });

    testWidgets('is tinted with a lighter accent colour in light mode',
        (tester) async {
      await pumpBreathe(tester);

      for (final petal in paintOf(tester, CupertinoBreathe).circles) {
        expect(petal.color.toARGB32(), 0xFFFEBF7B);
        // multiply rather than modulate: the same colours, without the dark
        // hairline the current renderer draws around a modulated petal
        expect(petal.blendMode, BlendMode.multiply);
      }
    });
  });
}
