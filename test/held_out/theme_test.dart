// Held-out: do the migrated themes resolve to what the original ThemeData
// (HEAD:lib/constants/theme.dart, Flutter 1.22) gave the widgets?
//
// Reference for the original defaults: Flutter 1.22's ThemeData factory
// (brightness light unless given, primarySwatch blue, Typography.material2014,
// accentColor -> colorScheme.secondary), its englishLike2014 text geometry
// and FlatButton/ButtonThemeData (min 88 x 36, horizontal padding 16,
// ButtonTextTheme.accent -> label in colorScheme.secondary).
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/screens/about_screen.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/model/quote.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

const int accentArgb = 0xFFDB8C39;
const int lightAccentArgb = 0xFFDF984D;
const int bgDarkArgb = 0xFF111015;
const int fgDarkArgb = 0xFFE7E7E8;
const int darkSurfaceArgb = 0xFF29282C;
const int lightSurfaceArgb = 0xFFF5F5F6;

/// Color.withOpacity as Flutter 1.22 computed it: 8 bit alpha, rounded.
int withOpacity(int argb, double opacity) =>
    ((255.0 * opacity).round() << 24) | (argb & 0x00FFFFFF);

typedef Slot = ({
  String originalName,
  TextStyle? Function(TextTheme) pick,
  String family, // '' = platform default
  int color,
  double size,
  FontWeight weight,
});

/// The original text theme, slot by slot: explicit values from HEAD
/// theme.dart, the rest (size, weight) from the 2014 geometry of Flutter 1.22.
List<Slot> originalSlots({required bool dark}) {
  final fg = dark ? fgDarkArgb : bgDarkArgb;
  final acc = dark ? accentArgb : lightAccentArgb;
  return [
    (originalName: 'button', pick: (t) => t.labelLarge, family: '', color: fg, size: 14, weight: FontWeight.w500),
    (originalName: 'headline6', pick: (t) => t.titleLarge, family: 'Varela', color: withOpacity(fg, 0.75), size: 20, weight: FontWeight.w500),
    (originalName: 'bodyText1', pick: (t) => t.bodyLarge, family: 'Varela', color: fg, size: 32, weight: FontWeight.w500),
    (originalName: 'headline5', pick: (t) => t.headlineSmall, family: 'Montserrat', color: acc, size: 24, weight: FontWeight.w500),
    (originalName: 'subtitle1', pick: (t) => t.titleMedium, family: 'Varela', color: fg, size: 18, weight: FontWeight.w600),
    (originalName: 'subtitle2', pick: (t) => t.titleSmall, family: 'Varela', color: withOpacity(fg, 0.8), size: 14, weight: FontWeight.w500),
    (originalName: 'headline4', pick: (t) => t.headlineMedium, family: 'Varela', color: fg, size: 34, weight: FontWeight.w400),
    // the one slot whose colour differs by more than fg/bg between themes
    (originalName: 'headline3', pick: (t) => t.displaySmall, family: 'Montserrat', color: dark ? accentArgb : bgDarkArgb, size: 45, weight: FontWeight.w500),
    (originalName: 'bodyText2', pick: (t) => t.bodyMedium, family: 'Varela', color: fg, size: 13, weight: FontWeight.w400),
    (originalName: 'caption', pick: (t) => t.bodySmall, family: 'Varela', color: fg, size: 13, weight: FontWeight.w400),
  ];
}

Future<ThemeData> resolvedTheme(WidgetTester tester, {required bool dark}) async {
  late ThemeData theme;
  await pumpHost(
    tester,
    Builder(builder: (context) {
      theme = Theme.of(context);
      return const SizedBox();
    }),
    state: AppState(isDarkMode: dark),
  );
  return theme;
}

Material materialOf(WidgetTester tester, Finder button) {
  return tester.widget<Material>(
    find.descendant(of: button, matching: find.byType(Material)).first,
  );
}

TextStyle labelStyle(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(label), matching: find.byType(RichText)),
  );
  return paragraph.text.style!;
}

void main() {
  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    group('held-out theme ($mode): colours', () {
      testWidgets('accent, backgrounds, surfaces, disabled and icon colours',
          (tester) async {
        final theme = await resolvedTheme(tester, dark: dark);

        // accentColor -> colorScheme.secondary
        expect(hex(theme.colorScheme.secondary.toARGB32()),
            hex(dark ? accentArgb : lightAccentArgb));
        expect(hex(theme.scaffoldBackgroundColor.toARGB32()),
            hex(dark ? bgDarkArgb : fgDarkArgb));
        expect(hex(theme.canvasColor.toARGB32()),
            hex(dark ? darkSurfaceArgb : lightSurfaceArgb));
        expect(hex(theme.disabledColor.toARGB32()),
            hex(dark ? 0xFF29282C : 0xFFD0D0D1));
        expect(hex(theme.iconTheme.color!.toARGB32()),
            hex(dark ? fgDarkArgb : bgDarkArgb));
        expect(theme.splashColor, Colors.transparent);
        expect(hex(theme.appBarTheme.backgroundColor!.toARGB32()),
            hex(dark ? bgDarkArgb : fgDarkArgb));
        expect(theme.appBarTheme.elevation, 0);
        expect(hex(theme.bottomAppBarTheme.color!.toARGB32()),
            hex(dark ? bgDarkArgb : fgDarkArgb));
        expect(theme.bottomAppBarTheme.elevation, 0);
      });

      testWidgets('keeps the defaults the original never overrode',
          (tester) async {
        final theme = await resolvedTheme(tester, dark: dark);

        // Neither original theme passed a brightness: both are "light"
        // themes as far as Material widgets are concerned, the dark one too
        expect(theme.brightness, Brightness.light);
        expect(theme.colorScheme.brightness, Brightness.light);
        // primarySwatch defaulted to blue
        expect(hex(theme.primaryColor.toARGB32()), hex(0xFF2196F3));
        expect(hex(theme.colorScheme.primary.toARGB32()), hex(0xFF2196F3));
        // Material 2 look and 2014 typography
        expect(theme.useMaterial3, isFalse);
        expect(theme.buttonTheme.textTheme, ButtonTextTheme.accent);
        expect(theme.cardColor, Colors.white);
        expect(theme.dividerColor, const Color(0x1F000000));
        expect(theme.unselectedWidgetColor, Colors.black54);
      });
    });

    group('held-out theme ($mode): text', () {
      testWidgets('every slot the original set resolves to the same style '
          'under its new name', (tester) async {
        final theme = await resolvedTheme(tester, dark: dark);

        for (final slot in originalSlots(dark: dark)) {
          final style = slot.pick(theme.textTheme)!;
          final why = '${slot.originalName} ($mode)';
          expect(hex(style.color!.toARGB32()), hex(slot.color), reason: why);
          expect(style.fontSize, slot.size, reason: why);
          expect(style.fontWeight, slot.weight, reason: why);
          if (slot.family.isEmpty) {
            // TextStyle(color: ...) only: the platform font of Material
            expect(style.fontFamily, 'Roboto', reason: why);
          } else {
            expect(style.fontFamily, startsWith(slot.family), reason: why);
          }
          expect(style.fontStyle, isNot(FontStyle.italic), reason: why);
          expect(style.decoration, TextDecoration.none, reason: why);
        }
      });

      testWidgets('slots the original left alone keep the 2014 defaults',
          (tester) async {
        final theme = await resolvedTheme(tester, dark: dark);

        // headline1 / headline2 / overline of Typography.material2014.black
        expect(theme.textTheme.displayLarge!.fontSize, 112);
        expect(theme.textTheme.displayLarge!.fontWeight, FontWeight.w100);
        expect(theme.textTheme.displayLarge!.color, Colors.black54);
        expect(theme.textTheme.displayMedium!.fontSize, 56);
        expect(theme.textTheme.labelSmall!.fontSize, 10);
        expect(theme.textTheme.labelSmall!.color, Colors.black);
      });
    });

    group('held-out theme ($mode): buttons', () {
      testWidgets('BEGIN: accent pill, 68 px corners, flat, sized like the '
          'FlatButton it replaced', (tester) async {
        await pumpHost(tester, MainScreen(), state: AppState(isDarkMode: dark));
        await tester.tap(find.text('Free'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('BEGIN'));
        await tester.pumpAndSettle();

        final button = find.widgetWithText(TextButton, 'BEGIN');
        final material = materialOf(tester, button);
        expect(hex(material.color!.toARGB32()),
            hex(dark ? accentArgb : lightAccentArgb));
        expect(material.elevation, 0);
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(68.0)),
        );

        // GoogleFonts.varelaRound(color: fgDark, w600, 18) in both themes
        final style = labelStyle(tester, 'BEGIN');
        expect(hex(style.color!.toARGB32()), hex(fgDarkArgb));
        expect(style.fontSize, 18);
        expect(style.fontWeight, FontWeight.w600);
        expect(style.fontFamily, startsWith('Varela'));

        // FlatButton: label + 18 all round (.padding) + 16 left and right
        // (ButtonThemeData padding), never smaller than 88 x 36
        final label = tester.getSize(find.text('BEGIN'));
        expect(
          tester.getSize(find.descendant(of: button, matching: find.byType(Material)).first),
          Size(label.width + 36 + 32, label.height + 36),
        );
      });

      testWidgets('END: pill in the theme\'s disabled colour with a grey '
          'label', (tester) async {
        await pumpHost(tester, const MeditationScreen(),
            state: AppState(isDarkMode: dark));

        final button = find.widgetWithText(TextButton, 'END');
        final material = materialOf(tester, button);
        expect(hex(material.color!.toARGB32()),
            hex(dark ? 0xFF29282C : 0xFFD0D0D1));
        expect(material.elevation, 0);
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(68.0)),
        );
        final style = labelStyle(tester, 'END');
        expect(hex(style.color!.toARGB32()), hex(0xFF707073));
        expect(style.fontSize, 18);
        expect(style.fontWeight, FontWeight.w600);

        final label = tester.getSize(find.text('END'));
        expect(
          tester.getSize(find.descendant(of: button, matching: find.byType(Material)).first),
          Size(label.width + 36 + 32, label.height + 36),
        );
        // Padding(horizontal: 21) around it, centred in the column
        expect(tester.getCenter(button).dx, moreOrLessEquals(225));
      });

      testWidgets('HOME: accent pill with a light label', (tester) async {
        await pumpHost(
          tester,
          CompletionScreen(quote: Quote(body: 'b', author: 'a')),
          state: AppState(isDarkMode: dark),
        );

        final button = find.widgetWithText(TextButton, 'HOME');
        final material = materialOf(tester, button);
        expect(hex(material.color!.toARGB32()),
            hex(dark ? accentArgb : lightAccentArgb));
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(68.0)),
        );
        final style = labelStyle(tester, 'HOME');
        expect(hex(style.color!.toARGB32()), hex(fgDarkArgb));
        expect(style.fontSize, 18);
        expect(style.fontWeight, FontWeight.w600);
        final label = tester.getSize(find.text('HOME'));
        expect(
          tester.getSize(find.descendant(of: button, matching: find.byType(Material)).first),
          Size(label.width + 36 + 32, label.height + 36),
        );
      });

      testWidgets('plain buttons (about screen): transparent, accent label '
          'in the button text style, 36 high in a 48 high tap target',
          (tester) async {
        await pumpHost(tester, const AboutScreen(),
            state: AppState(isDarkMode: dark));

        for (final label in ['Website', 'Attributions', 'Contact']) {
          final button = find.widgetWithText(TextButton, label);
          final material = materialOf(tester, button);
          // FlatButton without a colour: no fill
          expect(material.color == null || material.color!.a == 0, isTrue,
              reason: label);
          expect(material.elevation, 0, reason: label);

          // theme.textTheme.button.copyWith(color: colorScheme.secondary)
          final style = labelStyle(tester, label);
          expect(hex(style.color!.toARGB32()),
              hex(dark ? accentArgb : lightAccentArgb),
              reason: label);
          expect(style.fontSize, 14, reason: label);
          expect(style.fontWeight, FontWeight.w500, reason: label);

          final text = tester.getSize(find.text(label));
          final width = text.width + 32 < 88 ? 88.0 : text.width + 32;
          expect(
            tester.getSize(find.descendant(of: button, matching: find.byType(Material)).first),
            Size(width, 36),
            reason: label,
          );
          // MaterialTapTargetSize.padded on a phone
          expect(tester.getSize(button), Size(width, 48), reason: label);
        }
      });
    });

    group('held-out theme ($mode): chrome', () {
      testWidgets('app bar is flat and painted in the scaffold colour',
          (tester) async {
        await pumpHost(tester, const MeditationScreen(),
            state: AppState(isDarkMode: dark));

        final material = tester.widget<Material>(
          find.descendant(of: find.byType(AppBar), matching: find.byType(Material)).first,
        );
        expect(hex(material.color!.toARGB32()),
            hex(dark ? bgDarkArgb : fgDarkArgb));
        expect(material.elevation, 0);
        expect(tester.getSize(find.byType(AppBar)).height, 56);
      });

      testWidgets('status bar icons contrast with the app bar',
          (tester) async {
        await pumpHost(tester, const MeditationScreen(),
            state: AppState(isDarkMode: dark));

        // The original showed white status bar icons in BOTH themes: the
        // Flutter 1.22 AppBar took them from the brightness of the default
        // blue primary colour. On the light grey bar of the light theme they
        // were all but invisible. The framework now derives them from the
        // colour of the bar itself, and the app keeps that: dark icons on
        // the light bar, light icons on the dark one.
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          ),
        );
        expect(
          region.value.statusBarIconBrightness,
          dark ? Brightness.light : Brightness.dark,
        );
        expect(
          region.value.statusBarBrightness,
          dark ? Brightness.dark : Brightness.light,
        );
      });
    });
  }

  group('held-out theme: constants', () {
    test('palette is the original one', () {
      expect(hex(accent.toARGB32()), hex(accentArgb));
      expect(hex(lightAccent.toARGB32()), hex(lightAccentArgb));
      expect(hex(bgDark.toARGB32()), hex(bgDarkArgb));
      expect(hex(fgDark.toARGB32()), hex(fgDarkArgb));
      expect(hex(darkSurface.toARGB32()), hex(darkSurfaceArgb));
      expect(hex(lightSurface.toARGB32()), hex(lightSurfaceArgb));
    });
  });
}
