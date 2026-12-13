import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';

import '../helpers/recording_canvas.dart';
import '../helpers/test_app.dart';

const Duration session = Duration(minutes: 10);

Future<void> pumpCircle(WidgetTester tester) async {
  await pumpInApp(
    tester,
    Scaffold(
      body: Center(
        child: SizedBox.square(
          dimension: 300,
          child: CountdownCircle(duration: session),
        ),
      ),
    ),
  );
}

void main() {
  group('countdown ring', () {
    testWidgets('draws a thin accent ring in the middle of its square',
        (tester) async {
      await pumpCircle(tester);

      final ring = paintOf(tester, CountdownCircle).circles.single;

      expect(ring.center, const Offset(150, 150));
      // 30% of the shortest side
      expect(ring.radius, moreOrLessEquals(90));
      expect(ring.strokeWidth, 3.0);
      expect(
        ring.color.toARGB32(),
        lightAccent.withValues(alpha: 0.85).toARGB32(),
      );
    });

    testWidgets('starts empty, from the top of the ring', (tester) async {
      await pumpCircle(tester);

      final canvas = paintOf(tester, CountdownCircle);
      final arc = canvas.arcs.single;

      expect(arc.sweepAngle, 0.0);
      expect(arc.startAngle, 0.0);
      // The canvas is turned so that angle 0 points at 12 o'clock
      expect(canvas.rotations, [math.pi * 3 / 2]);
      expect(
        arc.rect,
        Rect.fromCircle(center: const Offset(150, 150), radius: 90),
      );
    });

    testWidgets('fills up steadily as the session goes by', (tester) async {
      double sweep() => paintOf(tester, CountdownCircle).arcs.single.sweepAngle;

      await pumpCircle(tester);

      await tester.pump(session ~/ 4);
      expect(sweep(), moreOrLessEquals(math.pi / 2));

      await tester.pump(session ~/ 4);
      expect(sweep(), moreOrLessEquals(math.pi));

      await tester.pump(session ~/ 4);
      expect(sweep(), moreOrLessEquals(math.pi * 3 / 2));
    });

    testWidgets('is a full ring when the session ends, and stays full',
        (tester) async {
      double sweep() => paintOf(tester, CountdownCircle).arcs.single.sweepAngle;

      await pumpCircle(tester);

      await tester.pump(session);
      expect(sweep(), moreOrLessEquals(math.pi * 2));

      await tester.pump(const Duration(minutes: 1));
      expect(sweep(), moreOrLessEquals(math.pi * 2));
    });
  });
}
