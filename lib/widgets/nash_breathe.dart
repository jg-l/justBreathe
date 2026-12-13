import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:just_breathe/utils/utils.dart';
import 'package:tinycolor2/tinycolor2.dart';

class CupertinoBreathe extends StatefulWidget {
  @override
  _CupertinoBreatheState createState() => _CupertinoBreatheState();
}

class _CupertinoBreatheState extends State<CupertinoBreathe>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 0.75,
        child: CustomPaint(
          painter: _BreathePainter(
            CurvedAnimation(
                parent: _controller,
                curve: Curves.easeOutQuart,
                reverseCurve: Curves.easeOutQuart),
            color: Theme.of(context).colorScheme.secondary,
            isDarkMode: isDark(context),
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BreathePainter extends CustomPainter {
  _BreathePainter(
    this.animation, {
    required this.isDarkMode,
    this.count = 6,
    required this.color,
  })  : circlePaint = Paint()
          ..color = isDarkMode
              ? color
              : TinyColor.fromColor(color).lighten(15).saturate(28).color
          ..blendMode = isDarkMode ? BlendMode.screen : BlendMode.multiply,
        super(repaint: animation);

  final Animation<double> animation;
  final int count;
  final Paint circlePaint;
  final Color color;
  final bool isDarkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide * 0.25) * animation.value;
    for (int index = 0; index < count; index++) {
      final indexAngle = (index * math.pi / count * 2);
      final angle = indexAngle + (math.pi * 1.5 * animation.value);
      final offset = Offset(math.sin(angle), math.cos(angle)) * radius * 0.985;
      canvas.drawCircle(center + offset * animation.value, radius, circlePaint);
    }
  }

  @override
  bool shouldRepaint(_BreathePainter oldDelegate) =>
      animation != oldDelegate.animation;
}
