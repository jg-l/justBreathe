// Shared scaffolding for the held-out tests.
//
// Every expectation in this directory is derived from the ORIGINAL sources
// (`git show HEAD:lib/...`, Flutter 1.22 era) or from first principles, not
// from the assertions of the main suite.
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/generated/l10n.dart';
import 'package:just_breathe/main.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/pages_routes.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/utils/sound.dart';
import 'package:material_ui/material_ui.dart';

/// The session timer ticks every 10 ms (`Timer.periodic` in the original).
const Duration tick = Duration(milliseconds: 10);

/// A screen exactly as wide as the app's design: the responsive wrapper
/// neither scales nor clamps it.
const Size designScreen = Size(450, 900);

class Gong {
  int count = 0;
  void call() => count++;
}

void useScreen(WidgetTester tester, Size size, {double pixelRatio = 1.0}) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = size * pixelRatio;
  addTearDown(tester.view.reset);
}

/// Pumps the real `MyApp`, exactly as `main()` does, with only the gong (and
/// optionally the initial state) replaced.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Size screen = designScreen,
  AppState? state,
  Gong? gong,
}) async {
  useScreen(tester, screen);
  final g = gong ?? Gong();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gongProvider.overrideWithValue(g.call),
        if (state != null)
          appStateProvider.overrideWith(() => AppStateNotifier(state)),
      ],
      child: MyApp(),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// Pumps [home] under the app's themes, delegates and providers, without the
/// responsive wrapper. Used where a widget has to be looked at in isolation.
Future<ProviderContainer> pumpHost(
  WidgetTester tester,
  Widget home, {
  Size screen = designScreen,
  AppState? state,
  Gong? gong,
  Locale? locale,
  TargetPlatform? platform,
}) async {
  useScreen(tester, screen);
  final g = gong ?? Gong();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gongProvider.overrideWithValue(g.call),
        if (state != null)
          appStateProvider.overrideWith(() => AppStateNotifier(state)),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final dark = ref.watch(appStateProvider).isDarkMode;
          return MaterialApp(
            localizationsDelegates: [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            locale: locale,
            theme: platform == null
                ? lightTheme
                : lightTheme.copyWith(platform: platform),
            darkTheme: platform == null
                ? darkTheme
                : darkTheme.copyWith(platform: platform),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            home: home,
          );
        },
      ),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

NavigatorState navigatorOf(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

/// Starts a session the way the BEGIN button of the original does:
/// `Navigator.push(PageRoutes.fade(() => MeditationScreen(), milliseconds: 300))`.
///
/// The first frame builds the session (and starts its stopwatch) offstage,
/// as every pushed route is while heroes are measured; the second frame, at
/// the same instant, puts it on stage. No time passes on the test clock.
Future<void> pushSession(WidgetTester tester) async {
  navigatorOf(tester).push(
    PageRoutes.fade(() => const MeditationScreen(), milliseconds: 300),
  );
  await tester.pump();
  await tester.pump();
}

/// A route's transition reports completion on the first frame strictly after
/// its duration; only then does the route underneath leave the stage.
Future<void> finishTransition(WidgetTester tester, int milliseconds) async {
  await tester.pump(Duration(milliseconds: milliseconds));
  await tester.pump(const Duration(milliseconds: 1));
}

/// Lets real (wall clock) time pass: the session measures time with a real
/// [Stopwatch] that the fake clock of the test does not drive.
Future<void> realTime(WidgetTester tester, Duration duration) async {
  await tester.runAsync(() => Future<void>.delayed(duration));
}

/// Parses `MM:SS` / `HH:MM:SS` back into seconds.
int parseClock(String text) {
  final parts = text.split(':').map(int.parse).toList();
  var total = 0;
  for (final part in parts) {
    total = total * 60 + part;
  }
  return total;
}

final Finder clockText = find.byWidgetPredicate(
  (widget) =>
      widget is Text && RegExp(r'^\d\d(:\d\d){1,2}$').hasMatch(widget.data ?? ''),
);

// ---------------------------------------------------------------------------
// Reference implementation of tinycolor 1.0.2 (the original dependency):
// every operation converts RGB (8 bit) -> HSL, changes one component, and
// converts back to an 8 bit RGB colour.
// ---------------------------------------------------------------------------

({double h, double s, double l}) _rgbToHsl(int r8, int g8, int b8) {
  final r = r8 / 255.0, g = g8 / 255.0, b = b8 / 255.0;
  final mx = math.max(r, math.max(g, b));
  final mn = math.min(r, math.min(g, b));
  var h = 0.0, s = 0.0;
  final l = (mx + mn) / 2;
  if (mx != mn) {
    final d = mx - mn;
    s = l > 0.5 ? d / (2.0 - mx - mn) : d / (mx + mn);
    if (mx == r) {
      h = (g - b) / d + (g < b ? 6 : 0);
    } else if (mx == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    h /= 6.0;
  }
  return (h: h, s: s, l: l);
}

double _hue2rgb(double p, double q, double t) {
  if (t < 0) t += 1;
  if (t > 1) t -= 1;
  if (t < 1 / 6) return p + (q - p) * 6 * t;
  if (t < 1 / 2) return q;
  if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
  return p;
}

int _hslToRgb(double h, double s, double l) {
  double r, g, b;
  if (s == 0) {
    r = g = b = l;
  } else {
    final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
    final p = 2 * l - q;
    r = _hue2rgb(p, q, h + 1 / 3);
    g = _hue2rgb(p, q, h);
    b = _hue2rgb(p, q, h - 1 / 3);
  }
  return 0xFF000000 |
      ((r * 255).round() << 16) |
      ((g * 255).round() << 8) |
      (b * 255).round();
}

int _adjust(int argb, {double dl = 0, double ds = 0}) {
  final hsl = _rgbToHsl((argb >> 16) & 0xFF, (argb >> 8) & 0xFF, argb & 0xFF);
  return _hslToRgb(
    hsl.h,
    (hsl.s + ds).clamp(0.0, 1.0),
    (hsl.l + dl).clamp(0.0, 1.0),
  );
}

/// `TinyColor(c).lighten(amount).color`
int refLighten(int argb, int amount) => _adjust(argb, dl: amount / 100);

/// `TinyColor(c).darken(amount).color`
int refDarken(int argb, int amount) => _adjust(argb, dl: -amount / 100);

/// `TinyColor(c).saturate(amount).color`
int refSaturate(int argb, int amount) => _adjust(argb, ds: amount / 100);

/// Largest per-channel difference between two ARGB colours.
int channelDistance(int a, int b) {
  var worst = 0;
  for (final shift in const [24, 16, 8, 0]) {
    worst = math.max(worst, (((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs());
  }
  return worst;
}

String hex(int argb) => '0x${argb.toRadixString(16).toUpperCase().padLeft(8, '0')}';

// ---------------------------------------------------------------------------
// A canvas that records what a painter does, paints included.
// ---------------------------------------------------------------------------

class DrawnCircle {
  DrawnCircle(this.center, this.radius, Paint paint)
      : color = paint.color,
        blendMode = paint.blendMode,
        style = paint.style,
        strokeWidth = paint.strokeWidth,
        strokeCap = paint.strokeCap,
        hasShader = paint.shader != null;
  final Offset center;
  final double radius;
  final Color color;
  final BlendMode blendMode;
  final PaintingStyle style;
  final double strokeWidth;
  final StrokeCap strokeCap;
  final bool hasShader;
}

class DrawnArc {
  DrawnArc(this.rect, this.start, this.sweep, this.useCenter, Paint paint)
      : style = paint.style,
        strokeWidth = paint.strokeWidth,
        strokeCap = paint.strokeCap,
        hasShader = paint.shader != null;
  final Rect rect;
  final double start;
  final double sweep;
  final bool useCenter;
  final PaintingStyle style;
  final double strokeWidth;
  final StrokeCap strokeCap;
  final bool hasShader;
}

class OpsCanvas implements Canvas {
  final List<String> ops = <String>[];
  final List<DrawnCircle> circles = <DrawnCircle>[];
  final List<DrawnArc> arcs = <DrawnArc>[];
  final List<Offset> translations = <Offset>[];
  final List<double> rotations = <double>[];

  @override
  void save() => ops.add('save');

  @override
  void restore() => ops.add('restore');

  @override
  void translate(double dx, double dy) {
    ops.add('translate');
    translations.add(Offset(dx, dy));
  }

  @override
  void rotate(double radians) {
    ops.add('rotate');
    rotations.add(radians);
  }

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    ops.add('drawCircle');
    circles.add(DrawnCircle(c, radius, paint));
  }

  @override
  void drawArc(Rect rect, double startAngle, double sweepAngle, bool useCenter,
      Paint paint) {
    ops.add('drawArc');
    arcs.add(DrawnArc(rect, startAngle, sweepAngle, useCenter, paint));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    ops.add('other:${invocation.memberName}');
    return null;
  }
}

Finder paintOfType(Type host) =>
    find.descendant(of: find.byType(host), matching: find.byType(CustomPaint));

/// Runs the painter that [host] builds, at the current animation value.
OpsCanvas record(WidgetTester tester, Type host) {
  final finder = paintOfType(host);
  final canvas = OpsCanvas();
  tester.widget<CustomPaint>(finder).painter!.paint(canvas, tester.getSize(finder));
  return canvas;
}
