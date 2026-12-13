// Held-out: the breathing animation (HEAD:lib/widgets/nash_breathe.dart) and
// the countdown ring (HEAD:lib/widgets/countdown_circle.dart).
//
// Expected geometry is recomputed here from the original formulas; expected
// colours come from a reference implementation of tinycolor 1.0.2, the
// colour library the original used (see support.dart).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const int accentArgb = 0xFFDB8C39; // HEAD theme.dart: accent
const int lightAccentArgb = 0xFFDF984D; // HEAD theme.dart: lightAccent

/// Where the original painter puts its six circles for an animation value
/// [v] on a canvas of [size].
List<({Offset center, double radius})> expectedPetals(Size size, double v) {
  final center = size.center(Offset.zero);
  final radius = (size.shortestSide * 0.25) * v;
  return [
    for (var index = 0; index < 6; index++)
      () {
        final indexAngle = index * math.pi / 6 * 2;
        final angle = indexAngle + (math.pi * 1.5 * v);
        final offset =
            Offset(math.sin(angle), math.cos(angle)) * radius * 0.985;
        return (center: center + offset * v, radius: radius);
      }(),
  ];
}

/// The controller runs 0 -> 1 in 3 s, then back in 3 s, for ever; the value
/// painted is easeOutQuart of the controller value in both directions.
double breatheValueAt(int milliseconds) {
  final phase = milliseconds % 6000;
  final linear = phase <= 3000 ? phase / 3000 : 1 - (phase - 3000) / 3000;
  return Curves.easeOutQuart.transform(linear);
}

Future<ProviderContainer> pumpBreathe(
  WidgetTester tester, {
  required Size box,
  bool dark = false,
}) {
  return pumpHost(
    tester,
    Scaffold(
      body: Center(
        child: SizedBox.fromSize(size: box, child: CupertinoBreathe()),
      ),
    ),
    state: AppState(isDarkMode: dark),
  );
}

Future<void> pumpRing(
  WidgetTester tester, {
  required Size box,
  required Duration duration,
  bool dark = false,
  Key? boundaryKey,
}) async {
  await pumpHost(
    tester,
    Scaffold(
      body: Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: SizedBox.fromSize(
            size: box,
            child: CountdownCircle(duration: duration),
          ),
        ),
      ),
    ),
    state: AppState(isDarkMode: dark),
  );
}

void expectPetals(OpsCanvas canvas, Size size, double v) {
  final expected = expectedPetals(size, v);
  expect(canvas.circles, hasLength(6));
  for (var i = 0; i < 6; i++) {
    expect(canvas.circles[i].radius,
        moreOrLessEquals(expected[i].radius, epsilon: 1e-6),
        reason: 'radius of petal $i at v=$v');
    expect(canvas.circles[i].center.dx,
        moreOrLessEquals(expected[i].center.dx, epsilon: 1e-6),
        reason: 'x of petal $i at v=$v');
    expect(canvas.circles[i].center.dy,
        moreOrLessEquals(expected[i].center.dy, epsilon: 1e-6),
        reason: 'y of petal $i at v=$v');
  }
}

void main() {
  group('held-out breathing animation', () {
    testWidgets('paints on a 3:4 portrait canvas centred in whatever box it '
        'is given', (tester) async {
      // wider than 3:4: limited by the height
      await pumpBreathe(tester, box: const Size(400, 400));
      expect(tester.getSize(paintOfType(CupertinoBreathe)), const Size(300, 400));
      expect(
        tester.getCenter(paintOfType(CupertinoBreathe)),
        tester.getCenter(find.byType(CupertinoBreathe)),
      );

      // taller than 3:4: limited by the width
      await pumpBreathe(tester, box: const Size(240, 600));
      expect(tester.getSize(paintOfType(CupertinoBreathe)), const Size(240, 320));
      expect(
        tester.getCenter(paintOfType(CupertinoBreathe)),
        tester.getCenter(find.byType(CupertinoBreathe)),
      );
    });

    testWidgets('follows the original formula through a whole breath, in and '
        'out', (tester) async {
      const box = Size(360, 480);
      await pumpBreathe(tester, box: box);

      var now = 0;
      expectPetals(record(tester, CupertinoBreathe), box, 0);
      // odd instants on purpose: both halves of the cycle, nothing symmetric
      for (final at in [250, 1000, 1700, 2999, 3000, 3400, 4000, 5000, 5700, 6000, 6300]) {
        await tester.pump(Duration(milliseconds: at - now));
        now = at;
        expectPetals(record(tester, CupertinoBreathe), box, breatheValueAt(at));
      }
    });

    testWidgets('breathing in is front-loaded, breathing out is back-loaded',
        (tester) async {
      const box = Size(300, 400);
      double radius() => record(tester, CupertinoBreathe).circles.first.radius;
      await pumpBreathe(tester, box: box);

      // One second in: already far beyond a third of the full radius of 75
      await tester.pump(const Duration(seconds: 1));
      expect(radius(), greaterThan(75 * 0.75));
      // One second out: has hardly started shrinking
      await tester.pump(const Duration(seconds: 3));
      expect(radius(), greaterThan(75 * 0.95));
      // Half a second before the end of the breath it is still half open
      await tester.pump(const Duration(milliseconds: 1500));
      expect(radius(), greaterThan(75 * 0.45));
      await tester.pump(const Duration(milliseconds: 500));
      expect(radius(), moreOrLessEquals(0, epsilon: 1e-6));
    });

    testWidgets('the petals never leave the canvas', (tester) async {
      const box = Size(300, 400);
      await pumpBreathe(tester, box: box);

      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        for (final petal in record(tester, CupertinoBreathe).circles) {
          final bounds =
              Rect.fromCircle(center: petal.center, radius: petal.radius);
          expect(bounds.left, greaterThanOrEqualTo(-0.001));
          expect(bounds.right, lessThanOrEqualTo(300.001));
          expect(bounds.top, greaterThanOrEqualTo(-0.001));
          expect(bounds.bottom, lessThanOrEqualTo(400.001));
        }
      }
    });

    testWidgets('light mode: filled circles of the lightened, saturated '
        'light accent, multiplied onto the background', (tester) async {
      await pumpBreathe(tester, box: const Size(300, 400));
      await tester.pump(const Duration(seconds: 1));

      // TinyColor(accentColor).lighten(15).saturate(28).color
      final expected = refSaturate(refLighten(lightAccentArgb, 15), 28);
      for (final petal in record(tester, CupertinoBreathe).circles) {
        expect(
          channelDistance(petal.color.toARGB32(), expected),
          0,
          reason: 'expected ${hex(expected)}, '
              'painted ${hex(petal.color.toARGB32())}',
        );
        // The original asked for modulate, which the current renderer draws with a
        // dark hairline around each petal; multiply gives the same colours
        // without it
        expect(petal.blendMode, BlendMode.multiply);
        expect(petal.style, PaintingStyle.fill);
        expect(petal.hasShader, isFalse);
      }
    });

    testWidgets('dark mode: the plain accent, screened onto the background',
        (tester) async {
      await pumpBreathe(tester, box: const Size(300, 400), dark: true);
      await tester.pump(const Duration(seconds: 1));

      for (final petal in record(tester, CupertinoBreathe).circles) {
        expect(hex(petal.color.toARGB32()), hex(accentArgb));
        expect(petal.blendMode, BlendMode.screen);
        expect(petal.style, PaintingStyle.fill);
      }
    });

    testWidgets('switching the theme mid-breath recolours it without '
        'restarting the breath', (tester) async {
      const box = Size(300, 400);
      final container = await pumpBreathe(tester, box: box);
      await tester.pump(const Duration(milliseconds: 1000));

      container.read(appStateProvider.notifier).toggleDarkMode();
      // the theme cross-fades for 200 ms
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final canvas = record(tester, CupertinoBreathe);
      expect(hex(canvas.circles.first.color.toARGB32()), hex(accentArgb));
      expect(canvas.circles.first.blendMode, BlendMode.screen);
      expectPetals(canvas, box, breatheValueAt(1700));

      container.read(appStateProvider.notifier).toggleDarkMode();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      final back = record(tester, CupertinoBreathe);
      expect(
        hex(back.circles.first.color.toARGB32()),
        hex(refSaturate(refLighten(lightAccentArgb, 15), 28)),
      );
      expect(back.circles.first.blendMode, BlendMode.multiply);
      expectPetals(back, box, breatheValueAt(2400));
    });

    testWidgets('in a zen session it fills the upper half of the screen and '
        'keeps breathing whatever the session timer does', (tester) async {
      await pumpHost(
        tester,
        const MeditationScreen(),
        state: AppState(isZenMode: true),
      );
      final size = tester.getSize(paintOfType(CupertinoBreathe));
      expect(size.width / size.height, moreOrLessEquals(0.75, epsilon: 1e-9));

      await tester.pump(const Duration(milliseconds: 1500));
      expectPetals(record(tester, CupertinoBreathe), size, breatheValueAt(1500));
      await tester.pump(const Duration(milliseconds: 3000));
      expectPetals(record(tester, CupertinoBreathe), size, breatheValueAt(4500));
    });
  });

  group('held-out countdown ring', () {
    const session = Duration(minutes: 5);

    testWidgets('draws, in order: the thin ring, then the arc on a canvas '
        'turned three quarters of a turn about the centre', (tester) async {
      await pumpRing(tester, box: const Size(300, 300), duration: session);
      await tester.pump(session ~/ 3);

      final canvas = record(tester, CountdownCircle);
      expect(canvas.ops, [
        'drawCircle',
        'save',
        'translate',
        'rotate',
        'translate',
        'drawArc',
        'restore',
      ]);
      expect(canvas.translations, const [Offset(150, 150), Offset(-150, -150)]);
      expect(canvas.rotations.single, moreOrLessEquals(math.pi * 3 / 2));
    });

    testWidgets('thin ring: 3 px round stroke at 30% of the shortest side, '
        'accent at 85% opacity; arc: 42 px round stroke with a gradient',
        (tester) async {
      await pumpRing(tester, box: const Size(300, 300), duration: session);
      await tester.pump(session ~/ 2);

      final canvas = record(tester, CountdownCircle);
      final ring = canvas.circles.single;
      expect(ring.center, const Offset(150, 150));
      expect(ring.radius, moreOrLessEquals(90));
      expect(ring.style, PaintingStyle.stroke);
      expect(ring.strokeWidth, 3.0);
      expect(ring.strokeCap, StrokeCap.round);
      // Color.withOpacity(0.85) on 8 bit channels: alpha 0xD9
      expect(hex(ring.color.toARGB32()), hex(0xD9DF984D));

      final arc = canvas.arcs.single;
      expect(arc.rect, Rect.fromCircle(center: const Offset(150, 150), radius: 90));
      expect(arc.start, 0.0);
      expect(arc.useCenter, isFalse);
      expect(arc.style, PaintingStyle.stroke);
      expect(arc.strokeWidth, 42.0);
      expect(arc.strokeCap, StrokeCap.round);
      expect(arc.hasShader, isTrue);
    });

    testWidgets('dark mode uses the darker accent for the thin ring',
        (tester) async {
      await pumpRing(tester,
          box: const Size(300, 300), duration: session, dark: true);

      final ring = record(tester, CountdownCircle).circles.single;
      expect(hex(ring.color.toARGB32()), hex(0xD9DB8C39));
    });

    testWidgets('is sized by the shortest side and centred, in a box that is '
        'not square', (tester) async {
      await pumpRing(tester, box: const Size(420, 260), duration: session);

      // AspectRatio(1.0): a 260 square in the middle of the box
      final paint = paintOfType(CountdownCircle);
      expect(tester.getSize(paint), const Size(260, 260));
      expect(tester.getCenter(paint), tester.getCenter(find.byType(CountdownCircle)));
      final canvas = record(tester, CountdownCircle);
      expect(canvas.circles.single.center, const Offset(130, 130));
      expect(canvas.circles.single.radius, moreOrLessEquals(78));
      expect(canvas.arcs.single.rect,
          Rect.fromCircle(center: const Offset(130, 130), radius: 78));
    });

    testWidgets('sweeps linearly: elapsed / duration of a full turn, at '
        'arbitrary instants and for any duration', (tester) async {
      for (final duration in const [
        Duration(minutes: 5),
        Duration(minutes: 120),
        Duration(seconds: 7),
      ]) {
        await pumpRing(tester, box: const Size(300, 300), duration: duration);
        var elapsed = Duration.zero;
        for (final fraction in [0.01, 0.137, 0.5, 0.731, 0.999]) {
          final target = duration * fraction;
          await tester.pump(target - elapsed);
          elapsed = target;
          expect(
            record(tester, CountdownCircle).arcs.single.sweep,
            moreOrLessEquals(
              2 * math.pi * elapsed.inMicroseconds / duration.inMicroseconds,
              epsilon: 1e-6,
            ),
            reason: '$duration at $fraction',
          );
        }
        // let the old ring go before the next duration
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('runs on its own clock: the 10 ms session ticks and rebuilds '
        'do not restart or speed it up', (tester) async {
      await pumpHost(tester, const MeditationScreen(), state: AppState());
      // 3000 rebuilds of the timer text later...
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(
        record(tester, CountdownCircle).arcs.single.sweep,
        moreOrLessEquals(2 * math.pi * 30 / 300, epsilon: 1e-6),
      );
    });

    testWidgets('the gradient runs from a lightened to a darkened accent '
        'across the ring (pixels)', (tester) async {
      const key = ValueKey('ring');
      const duration = Duration(seconds: 10);
      await pumpRing(
        tester,
        box: const Size(300, 300),
        duration: duration,
        boundaryKey: key,
      );
      // A full ring
      await tester.pump(duration);
      await tester.pump(const Duration(seconds: 1));

      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      late ByteData pixels;
      await tester.runAsync(() async {
        final ui.Image image = await boundary.toImage();
        pixels = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        image.dispose();
      });
      int pixel(int x, int y) {
        final i = (y * 300 + x) * 4;
        return (pixels.getUint8(i + 3) << 24) |
            (pixels.getUint8(i) << 16) |
            (pixels.getUint8(i + 1) << 8) |
            pixels.getUint8(i + 2);
      }

      // LinearGradient(topCenter -> bottomCenter) over the ring's bounding
      // square, with colours [lighten(8), accent, darken(5)], drawn on a
      // canvas rotated by 270°: its start lands on the LEFT of the ring, its
      // end on the RIGHT, its middle on the vertical axis.
      final left = pixel(60, 150);
      final top = pixel(150, 60);
      final bottom = pixel(150, 240);
      final right = pixel(240, 150);
      void near(int actual, int expected, String where) {
        expect(
          channelDistance(actual, expected),
          lessThanOrEqualTo(3),
          reason: '$where: expected ~${hex(expected)}, got ${hex(actual)}',
        );
      }

      near(left, refLighten(lightAccentArgb, 8), 'start of the gradient');
      near(top, lightAccentArgb, 'middle (12 o\'clock)');
      near(bottom, lightAccentArgb, 'middle (6 o\'clock)');
      near(right, refDarken(lightAccentArgb, 5), 'end of the gradient');
      // and the hole of the ring is not painted
      expect(pixel(150, 150) >> 24, 0);
    });
  });
}
