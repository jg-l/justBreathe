import 'package:material_ui/material_ui.dart';
import 'package:just_breathe/generated/l10n.dart';

/// Guides box breathing: a marker travels clockwise round a square, one side
/// per phase (breathe in, hold, breathe out, hold), each lasting [sideLength].
///
/// One controller drives both the marker and the phase label, so the two can
/// never drift apart.
class BoxBreathe extends StatefulWidget {
  const BoxBreathe({required this.sideLength, Key? key}) : super(key: key);

  /// How long each of the four phases lasts
  final Duration sideLength;

  @override
  _BoxBreatheState createState() => _BoxBreatheState();
}

/// The phase (0: breathe in, 1: hold, 2: breathe out, 3: hold) at [cycle],
/// the fraction of the whole box travelled
int _phaseAt(double cycle) => (cycle * 4).floor() % 4;

class _BoxBreatheState extends State<BoxBreathe>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.sideLength * 4,
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final labels = [s.breatheInLabel, s.holdLabel, s.breatheOutLabel, s.holdLabel];
    return Center(
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CustomPaint(
                painter: _BoxPainter(
                  _controller,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => Text(
                labels[_phaseAt(_controller.value)],
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.animation, {required this.color})
      : super(repaint: animation);

  /// The fraction of the whole box travelled, 0 to 1
  final Animation<double> animation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final markerRadius = size.shortestSide * 0.04;
    // 0.7 of the area: the marker stays inside it even on a corner
    final square = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.shortestSide * 0.7,
      height: size.shortestSide * 0.7,
    );

    canvas.drawRect(
      square,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawCircle(
      _markerAt(square, animation.value),
      markerRadius,
      Paint()..color = color,
    );
  }

  /// Clockwise from the bottom left corner, at constant speed: up the left
  /// side, along the top, down the right side, back along the bottom
  Offset _markerAt(Rect square, double cycle) {
    final along = cycle * 4;
    final f = along - along.floor();
    switch (_phaseAt(cycle)) {
      case 0:
        return Offset.lerp(square.bottomLeft, square.topLeft, f)!;
      case 1:
        return Offset.lerp(square.topLeft, square.topRight, f)!;
      case 2:
        return Offset.lerp(square.topRight, square.bottomRight, f)!;
      default:
        return Offset.lerp(square.bottomRight, square.bottomLeft, f)!;
    }
  }

  @override
  bool shouldRepaint(_BoxPainter oldDelegate) =>
      animation != oldDelegate.animation || color != oldDelegate.color;
}
