// Held-out: the responsive wrapper of lib/main.dart.
//
// The original was
//
//   ResponsiveWrapper.builder(widget,
//     maxWidth: 1200, minWidth: 450, defaultScale: true,
//     breakpoints: [450 resize, 800 autoScale, 1000 autoScale, 1200 resize,
//                   2460 autoScale "4K"],
//     background: Container(color: isDark ? bgDark : fgDark))
//
// with responsive_framework 0.0.4. `original()` below is that package's
// algorithm for this configuration, since checked against the 0.0.4 source
// from pub.dev:
//
//   active breakpoint = the largest breakpoint <= window width, or the
//     default one (minWidth, defaultScale) below the smallest;
//   screenWidth  = window width, unless it exceeds maxWidth: then maxWidth,
//     or maxWidth + (window - breakpoint) when the active breakpoint is
//     above maxWidth and auto-scales;
//   scaledWidth  = screenWidth when the breakpoint resizes; the breakpoint
//     when it auto-scales; maxWidth when it auto-scales above maxWidth.
//
// The child is laid out `scaledWidth` wide and shown `screenWidth` wide,
// top-centred over the background.
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/main.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

({double layoutWidth, double shownWidth}) original(double window) {
  const maxWidth = 1200.0;
  final ({double at, bool autoScale}) active = [
    (at: 2460.0, autoScale: true),
    (at: 1200.0, autoScale: false),
    (at: 1000.0, autoScale: true),
    (at: 800.0, autoScale: true),
    (at: 450.0, autoScale: false),
  ].firstWhere(
    (breakpoint) => window >= breakpoint.at,
    orElse: () => (at: 450.0, autoScale: true), // minWidth, defaultScale
  );

  double shown = window;
  if (window > maxWidth) {
    shown = active.at > maxWidth && active.autoScale
        ? maxWidth + (window - active.at)
        : maxWidth;
  }
  final double layout;
  if (!active.autoScale) {
    layout = shown;
  } else if (active.at > maxWidth) {
    layout = maxWidth;
  } else {
    layout = active.at;
  }
  return (layoutWidth: layout, shownWidth: shown);
}

Future<void> launch(WidgetTester tester, Size window, {bool dark = false}) async {
  await pumpApp(tester, screen: window, state: AppState(isDarkMode: dark));
  await tester.pumpAndSettle();
}

void main() {
  group('held-out responsive wrapper: the reference itself', () {
    test('matches the documented behaviour of the original configuration', () {
      expect(original(390), (layoutWidth: 450.0, shownWidth: 390.0));
      expect(original(450), (layoutWidth: 450.0, shownWidth: 450.0));
      expect(original(799), (layoutWidth: 799.0, shownWidth: 799.0));
      expect(original(800), (layoutWidth: 800.0, shownWidth: 800.0));
      expect(original(900), (layoutWidth: 800.0, shownWidth: 900.0));
      expect(original(1100), (layoutWidth: 1000.0, shownWidth: 1100.0));
      expect(original(1200), (layoutWidth: 1200.0, shownWidth: 1200.0));
      expect(original(1920), (layoutWidth: 1200.0, shownWidth: 1200.0));
      expect(original(2460), (layoutWidth: 1200.0, shownWidth: 1200.0));
      expect(original(3840), (layoutWidth: 1200.0, shownWidth: 2580.0));
    });
  });

  group('held-out responsive wrapper: phones and tablets (up to 1200)', () {
    for (final width in <double>[
      320, 360, 390, 414, 449, 449.5, // scaled down from 450
      450, 451, 600, 768, 799.5, // resized
      800, 834, 900, 999, // scaled up from 800
      1000, 1024, 1100, 1199, // scaled up from 1000
      1200, // resized
    ]) {
      testWidgets('$width wide', (tester) async {
        const height = 900.0;
        await launch(tester, Size(width, height));
        final expected = original(width);
        final scale = expected.shownWidth / expected.layoutWidth;

        final box = tester.renderObject<RenderBox>(find.byType(MainScreen));
        expect(box.size.width,
            moreOrLessEquals(expected.layoutWidth, epsilon: 1e-6));
        // the height is scaled by the same factor, so that it fills the window
        expect(box.size.height, moreOrLessEquals(height / scale, epsilon: 1e-6));

        // On screen it fills the window exactly, whatever the scale
        final shown = tester.getRect(find.byType(MainScreen));
        final why = 'laid out ${box.size.width} wide, to be shown at '
            'x${scale.toStringAsFixed(4)}; on screen it covers $shown '
            'of a ${width}x$height window';
        expect(shown.left, moreOrLessEquals(0, epsilon: 1e-6), reason: why);
        expect(shown.top, moreOrLessEquals(0, epsilon: 1e-6), reason: why);
        expect(shown.width, moreOrLessEquals(width, epsilon: 1e-6),
            reason: why);
        expect(shown.height, moreOrLessEquals(height, epsilon: 1e-6),
            reason: why);

        // What the screens see through MediaQuery (the original overrode it
        // with the scaled size: the app sizes photos and gaps from it)
        final media = MediaQuery.of(tester.element(find.byType(MainScreen)));
        expect(media.size.width,
            moreOrLessEquals(expected.layoutWidth, epsilon: 1e-6));
        expect(media.size.height,
            moreOrLessEquals(height / scale, epsilon: 1e-6));
      });
    }
  });

  group('held-out responsive wrapper: wider than 1200', () {
    for (final width in <double>[1201, 1280, 1440, 1920, 2459]) {
      testWidgets('$width wide: a 1200 wide column, unscaled, centred',
          (tester) async {
        const height = 1000.0;
        await launch(tester, Size(width, height));

        final box = tester.renderObject<RenderBox>(find.byType(MainScreen));
        expect(box.size, const Size(1200, height));
        final shown = tester.getRect(find.byType(MainScreen));
        expect(shown.width, moreOrLessEquals(1200, epsilon: 1e-6));
        expect(shown.height, moreOrLessEquals(height, epsilon: 1e-6));
        expect(shown.center.dx, moreOrLessEquals(width / 2, epsilon: 1e-6));
        expect(shown.top, 0);
        final media = MediaQuery.of(tester.element(find.byType(MainScreen)));
        expect(media.size, const Size(1200, height));
      });
    }

    for (final width in <double>[2460, 2560, 3000, 3840]) {
      testWidgets('$width wide ("4K" breakpoint): the 1200 wide layout is '
          'scaled up to 1200 + (width - 2460)', (tester) async {
        const height = 1600.0;
        await launch(tester, Size(width, height));
        final expected = original(width);

        final box = tester.renderObject<RenderBox>(find.byType(MainScreen));
        expect(box.size.width, moreOrLessEquals(1200, epsilon: 1e-6));
        final shown = tester.getRect(find.byType(MainScreen));
        expect(shown.width,
            moreOrLessEquals(expected.shownWidth, epsilon: 1e-6));
        expect(shown.center.dx, moreOrLessEquals(width / 2, epsilon: 1e-6));
      });
    }
  });

  group('held-out responsive wrapper: background', () {
    for (final dark in [false, true]) {
      testWidgets('the bars beside the app are painted in the '
          '${dark ? 'dark' : 'light'} background colour', (tester) async {
        await launch(tester, const Size(1600, 900), dark: dark);

        // A box in the theme's background colour covering the whole window,
        // behind the app
        final backgrounds = find.byWidgetPredicate((widget) {
          final color = switch (widget) {
            ColoredBox(:final color) => color,
            Container(:final color?) => color,
            _ => null,
          };
          return color != null &&
              color.toARGB32() == (dark ? 0xFF111015 : 0xFFE7E7E8);
        });
        expect(
          backgrounds.evaluate().any((element) =>
              tester.getRect(find.byWidget(element.widget)) ==
              const Rect.fromLTWH(0, 0, 1600, 900)),
          isTrue,
        );
      });
    }

    testWidgets('follows the theme switch', (tester) async {
      final container = await pumpApp(tester, screen: const Size(1600, 900));
      await tester.pumpAndSettle();
      Color background() => tester
          .widgetList<ColoredBox>(find.byType(ColoredBox))
          .firstWhere((box) => tester.getSize(find.byWidget(box)) ==
              const Size(1600, 900))
          .color;
      expect(hex(background().toARGB32()), hex(0xFFE7E7E8));

      container.read(appStateProvider.notifier).toggleDarkMode();
      await tester.pumpAndSettle();
      expect(hex(background().toARGB32()), hex(0xFF111015));
    });
  });

  group('held-out scaledDesignWidth', () {
    test('names the layout width of the original wrapper for every width '
        'from 1 to 2459 (null meaning: the available width, 1200 at most)',
        () {
      for (var tenths = 10; tenths < 24600; tenths++) {
        final width = tenths / 10;
        final available = width > 1200 ? 1200.0 : width;
        expect(
          scaledDesignWidth(width) ?? available,
          original(width).layoutWidth,
          reason: 'at $width',
        );
      }
    });
  });
}
