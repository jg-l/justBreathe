import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

typedef PaintedCircle = ({
  Offset center,
  double radius,
  Color color,
  BlendMode blendMode,
  double strokeWidth,
});

typedef PaintedArc = ({Rect rect, double startAngle, double sweepAngle});

typedef PaintedRect = ({
  Rect rect,
  Color color,
  PaintingStyle style,
  double strokeWidth,
});

/// A canvas that remembers the shapes drawn on it instead of rendering them,
/// so that a painter's geometry can be asserted on directly.
class RecordingCanvas implements Canvas {
  final List<PaintedCircle> circles = <PaintedCircle>[];
  final List<PaintedArc> arcs = <PaintedArc>[];
  final List<PaintedRect> rects = <PaintedRect>[];
  final List<double> rotations = <double>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    circles.add((
      center: c,
      radius: radius,
      color: paint.color,
      blendMode: paint.blendMode,
      strokeWidth: paint.strokeWidth,
    ));
  }

  @override
  void drawArc(Rect rect, double startAngle, double sweepAngle, bool useCenter,
      Paint paint) {
    arcs.add((rect: rect, startAngle: startAngle, sweepAngle: sweepAngle));
  }

  @override
  void drawRect(Rect rect, Paint paint) {
    rects.add((
      rect: rect,
      color: paint.color,
      style: paint.style,
      strokeWidth: paint.strokeWidth,
    ));
  }

  @override
  void rotate(double radians) => rotations.add(radians);

  // save, restore, translate... are not interesting to the tests
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Finds the [CustomPaint] that [host] builds
Finder customPaintOf(Type host) {
  return find.descendant(
    of: find.byType(host),
    matching: find.byType(CustomPaint),
  );
}

/// Runs the painter built by [host] at the current point of its animation and
/// returns what it drew.
RecordingCanvas paintOf(WidgetTester tester, Type host) {
  final finder = customPaintOf(host);
  final canvas = RecordingCanvas();
  tester.widget<CustomPaint>(finder).painter!.paint(
        canvas,
        tester.getSize(finder),
      );
  return canvas;
}
