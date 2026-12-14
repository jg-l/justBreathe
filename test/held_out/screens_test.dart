// Held-out: the screens and small widgets, against the original sources
// (HEAD:lib/screens/*.dart, HEAD:lib/widgets/*.dart, HEAD:lib/pages_routes.dart).
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:just_breathe/model/quote.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/pages_routes.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/about_screen.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';
import 'package:just_breathe/widgets/settings_card.dart';
import 'package:just_breathe/widgets/sun_and_moon_switcher.dart';
import 'package:just_breathe/widgets/timer_countdown.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'support.dart';

const int accentArgb = 0xFFDB8C39;
const int lightAccentArgb = 0xFFDF984D;
const int bgDarkArgb = 0xFF111015;
const int fgDarkArgb = 0xFFE7E7E8;
const int darkSurfaceArgb = 0xFF29282C;
const int lightSurfaceArgb = 0xFFF5F5F6;

/// HEAD main_screen.dart: the three hard-coded modes
const modes = [
  (
    title: 'Free',
    subtitle: 'Follow your intuition and breathe freely',
    image:
        'https://images.unsplash.com/photo-1592130672383-00c96d75706b?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=crop&w=668&q=80',
  ),
  (
    title: 'Box',
    subtitle:
        'Instill calm and dispel anxiety by controlling the four corners of breathing.',
    image:
        'https://images.unsplash.com/photo-1592634047088-7a1f85644183?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=crop&w=1650&q=80',
  ),
  (
    title: 'Wim Hof',
    subtitle: 'Reduce stress, inflammation, and improve breathing efficiency.',
    image:
        'https://images.unsplash.com/photo-1485809108442-19e5b56de493?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=crop&w=1652&q=80',
  ),
];

class RecordingLauncher extends UrlLauncherPlatform {
  final List<String> asked = <String>[];
  final List<String> launched = <String>[];
  bool can = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async {
    asked.add(url);
    return can;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }

  @override
  Future<bool> launch(
    String url, {
    required bool useSafariVC,
    required bool useWebView,
    required bool enableJavaScript,
    required bool enableDomStorage,
    required bool universalLinksOnly,
    required Map<String, String> headers,
    String? webOnlyWindowName,
  }) async {
    launched.add(url);
    return true;
  }
}

BoxDecoration cardDecoration(WidgetTester tester, String title) {
  final container = tester.widget<AnimatedContainer>(
    find.ancestor(
      of: find.text(title),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return container.decoration! as BoxDecoration;
}

BoxDecoration settingsDecoration(WidgetTester tester, String label) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.widgetWithText(SettingsCard, label),
          matching: find.byType(Container),
        )
        .first,
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  group('held-out main screen', () {
    testWidgets('shows the three modes of the original, in order, with their '
        'descriptions and photos', (tester) async {
      await pumpHost(tester, MainScreen());
      await tester.pumpAndSettle();

      final cards = tester
          .widgetList<BreatheModeCard2>(
              find.byType(BreatheModeCard2, skipOffstage: false))
          .toList();
      expect(cards, hasLength(3));
      for (var i = 0; i < 3; i++) {
        expect(cards[i].title, modes[i].title);
        expect(cards[i].subtitle, modes[i].subtitle);
        expect(cards[i].image, modes[i].image);
      }
      final photos = tester
          .widgetList<Image>(find.byType(Image, skipOffstage: false))
          .map((image) => (image.image as NetworkImage).url)
          .toList();
      expect(photos, [for (final mode in modes) mode.image]);
    });

    testWidgets('lays a mode card out as the original: 36 margin, 36 corner '
        'radius, photo one seventh of the screen high, surface colour',
        (tester) async {
      await pumpHost(tester, MainScreen(), screen: const Size(450, 910));
      await tester.pumpAndSettle();

      final card = find.ancestor(
        of: find.text('Free'),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getRect(card).left, 0);
      expect(tester.getSize(card).width, 450);
      final decoration = cardDecoration(tester, 'Free');
      expect(hex(decoration.color!.toARGB32()), hex(lightSurfaceArgb));
      expect(decoration.borderRadius, BorderRadius.circular(36.0));
      expect(tester.widget<AnimatedContainer>(card).margin,
          const EdgeInsets.all(36.0));
      expect(tester.widget<AnimatedContainer>(card).duration,
          const Duration(milliseconds: 400));

      final photo = find.descendant(of: card, matching: find.byType(Image));
      expect(tester.getSize(photo), const Size(450 - 72, 910 / 7));
      expect(tester.widget<Image>(photo).fit, BoxFit.cover);
    });

    testWidgets('a closed card has no shadow, an open one has the soft one',
        (tester) async {
      await pumpHost(tester, MainScreen());
      await tester.pumpAndSettle();

      var shadow = cardDecoration(tester, 'Free').boxShadow!.single;
      expect(shadow.blurRadius, 0);
      expect(shadow.spreadRadius, 0);
      expect(hex(shadow.color.toARGB32()), hex(0x26000000)); // black, 15%

      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
      shadow = cardDecoration(tester, 'Free').boxShadow!.single;
      expect(shadow.blurRadius, 12.0);
      expect(shadow.spreadRadius, 0.8);
      expect(hex(shadow.color.toARGB32()), hex(0x26000000));

      // the others stay closed
      expect(cardDecoration(tester, 'Box').boxShadow!.single.blurRadius, 0);
    });

    testWidgets('the whole card toggles its settings, not just the title',
        (tester) async {
      await pumpHost(tester, MainScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Follow your intuition and breathe freely'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsCard), findsNWidgets(3));

      await tester.tap(find.byType(Image).first);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsCard), findsNothing);
    });

    testWidgets('every mode has its own settings panel over the same shared '
        'settings', (tester) async {
      final container = await pumpHost(tester, MainScreen(),
          screen: const Size(450, 3000));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Box'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsCard), findsNWidgets(4));
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Box'),
            matching: find.byType(BreatheModeCard2),
          ),
          matching: find.text('BEGIN'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Wim Hof'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsCard), findsNWidgets(7));
      expect(find.text('BEGIN'), findsNWidgets(2));

      // Zen mode switched on in one card shows in the other
      final zenSwitches = find.descendant(
        of: find.widgetWithText(SettingsCard, 'Zen Mode'),
        matching: find.byType(CupertinoSwitch),
      );
      await tester.tap(zenSwitches.first);
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).isZenMode, isTrue);
      expect(
        tester.widgetList<CupertinoSwitch>(zenSwitches).map((s) => s.value),
        [true, true],
      );
    });

    testWidgets('settings rows: icons, order, labels, shapes and paddings of '
        'the original', (tester) async {
      await pumpHost(tester, MainScreen());
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      final rows =
          tester.widgetList<SettingsCard>(find.byType(SettingsCard)).toList();
      expect(rows.map((row) => (row.title as Text).data),
          ['Duration', 'Play Sounds', 'Zen Mode']);
      expect(rows.map((row) => (row.leading as Icon).icon), [
        Ionicons.ios_hourglass,
        Ionicons.ios_musical_note,
        Ionicons.ios_heart,
      ]);
      // isFlat / start / end as in the original
      expect(rows.map((row) => row.isFlat), [false, true, false]);
      expect(rows.map((row) => row.start), [false, false, false]);
      expect(rows.map((row) => row.end), [false, false, true]);

      // Only the last row is rounded, at the bottom, by 20
      expect(settingsDecoration(tester, 'Duration').borderRadius,
          BorderRadius.zero);
      expect(settingsDecoration(tester, 'Play Sounds').borderRadius,
          BorderRadius.zero);
      expect(
        settingsDecoration(tester, 'Zen Mode').borderRadius,
        const BorderRadius.vertical(bottom: Radius.circular(20.0)),
      );
      for (final label in ['Duration', 'Play Sounds', 'Zen Mode']) {
        expect(hex(settingsDecoration(tester, label).color!.toARGB32()),
            hex(lightSurfaceArgb));
        final row = find.widgetWithText(SettingsCard, label);
        // padding: vertical 24, horizontal 32; then icon, 21 gap, label
        final icon = find.descendant(of: row, matching: find.byType(Icon)).first;
        expect(tester.getTopLeft(icon).dx - tester.getTopLeft(row).dx, 32);
        expect(
          tester.getTopLeft(find.text(label)).dx - tester.getTopRight(icon).dx,
          21,
        );
        final trailing = label == 'Duration'
            ? find.descendant(of: row, matching: find.byType(DropdownButton<Duration>))
            : find.descendant(of: row, matching: find.byType(CupertinoSwitch));
        expect(
          tester.getTopRight(row).dx - tester.getTopRight(trailing).dx,
          32,
        );
        // the icons take the theme's icon colour
        expect(
          hex(IconTheme.of(tester.element(icon)).color!.toARGB32()),
          hex(bgDarkArgb),
        );
      }
    });

    testWidgets('dark mode: cards and settings rows take the dark surface, '
        'icons and labels the light foreground', (tester) async {
      await pumpHost(tester, MainScreen(), state: AppState(isDarkMode: true));
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      expect(hex(cardDecoration(tester, 'Free').color!.toARGB32()),
          hex(darkSurfaceArgb));
      for (final label in ['Duration', 'Play Sounds', 'Zen Mode']) {
        expect(hex(settingsDecoration(tester, label).color!.toARGB32()),
            hex(darkSurfaceArgb));
        // subtitle1 of the dark theme
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(hex(style.color!.toARGB32()), hex(fgDarkArgb));
        expect(style.fontSize, 18);
        expect(style.fontWeight, FontWeight.w600);
        final icon = find.descendant(
            of: find.widgetWithText(SettingsCard, label),
            matching: find.byType(Icon)).first;
        expect(hex(IconTheme.of(tester.element(icon)).color!.toARGB32()),
            hex(fgDarkArgb));
      }
      // headline5 (accent) for the mode name, headline6 (75% fg) below it
      final title = tester.widget<Text>(find.text('Free')).style!;
      expect(hex(title.color!.toARGB32()), hex(accentArgb));
      expect(title.fontSize, 24);
      final subtitle = tester
          .widget<Text>(find.text('Follow your intuition and breathe freely'))
          .style!;
      expect(hex(subtitle.color!.toARGB32()), hex(0xBFE7E7E8));
      expect(subtitle.fontSize, 20);
      expect(
        hex(Theme.of(tester.element(find.byType(MainScreen)))
            .scaffoldBackgroundColor
            .toARGB32()),
        hex(bgDarkArgb),
      );
    });

    testWidgets('switches are accent-coloured Cupertino switches of the '
        'standard size', (tester) async {
      await pumpHost(tester, MainScreen(), state: AppState(playSounds: true));
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      final switches = find.byType(CupertinoSwitch);
      expect(switches, findsNWidgets(2));
      for (final element in switches.evaluate()) {
        final widget = element.widget as CupertinoSwitch;
        // `activeColor: accent` in the original, in both themes
        expect(hex(widget.activeTrackColor!.toARGB32()), hex(accentArgb));
        expect(element.size, const Size(59, 39));
      }
    });

    testWidgets('the duration menu lists the presets as "N minutes" in the '
        'light 18 px style and applies the choice', (tester) async {
      final container = await pumpHost(tester, MainScreen());
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      final dropdown = tester.widget<DropdownButton<Duration>>(
          find.byType(DropdownButton<Duration>));
      expect(dropdown.value, const Duration(minutes: 5));
      expect(
        dropdown.items!.map((item) => item.value!.inMinutes),
        [5, 10, 15, 20, 30, 45, 60, 120],
      );
      expect(
        dropdown.items!.map((item) => (item.child as Text).data),
        [for (final m in [5, 10, 15, 20, 30, 45, 60, 120]) '$m minutes'],
      );
      final itemStyle = (dropdown.items!.first.child as Text).style!;
      expect(itemStyle.fontWeight, FontWeight.w300);
      expect(itemStyle.fontSize, 18);

      await tester.ensureVisible(find.text('5 minutes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 minutes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('120 minutes').last);
      await tester.pumpAndSettle();

      expect(container.read(appStateProvider).duration,
          const Duration(hours: 2));
      expect(container.read(appStateProvider).isZenMode, isFalse);
      expect(container.read(appStateProvider).playSounds, isFalse);
      expect(find.text('120 minutes'), findsOneWidget);
    });

    testWidgets('BEGIN pushes the session over the main screen (it is not a '
        'replacement) with a 300 ms fade', (tester) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BEGIN'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('BEGIN'));
      await tester.pump();
      await tester.pump();
      double fade() => tester
          .widget<FadeTransition>(find
              .ancestor(
                of: find.byType(MeditationScreen),
                matching: find.byType(FadeTransition),
              )
              .first)
          .opacity
          .value;
      expect(fade(), 0.0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(fade(),
          moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6));
      await finishTransition(tester, 150);
      expect(fade(), 1.0);

      // The main screen is kept underneath, settings still open
      expect(find.byType(MainScreen), findsNothing);
      expect(find.byType(MainScreen, skipOffstage: false), findsOneWidget);
      expect(navigatorOf(tester).canPop(), isTrue);
      expect(find.text('BEGIN', skipOffstage: false), findsOneWidget);
    });

    testWidgets('the session takes the settings as they are when BEGIN is '
        'pressed', (tester) async {
      final gong = Gong();
      final container = await pumpApp(tester, gong: gong);
      await tester.pumpAndSettle();
      container.read(appStateProvider.notifier)
        ..setDuration(const Duration(minutes: 30))
        ..togglePlaySounds()
        ..toggleZenMode();
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BEGIN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BEGIN'));
      await tester.pump();
      await tester.pump();

      final timer = tester.widget<TimerCountdown>(find.byType(TimerCountdown));
      expect(timer.duration, const Duration(minutes: 30));
      expect(timer.zenMode, isTrue);
      expect(timer.playSounds, isTrue);
      expect(gong.count, 1);
    });

    testWidgets('logo: the lotus, 50 wide, tinted with the accent, centred '
        'in a bar with no back button', (tester) async {
      await pumpHost(tester, MainScreen());
      await tester.pumpAndSettle();

      final logo = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(logo.width, 50);
      expect(logo.fit, BoxFit.contain);
      // `color: accent` with flutter_svg's default srcIn blend
      expect(logo.colorFilter,
          const ColorFilter.mode(Color(accentArgb), BlendMode.srcIn));
      expect(logo.semanticsLabel, 'justBreathe logo');
      expect(tester.getCenter(find.byType(SvgPicture)).dx,
          moreOrLessEquals(225, epsilon: 0.5));
      expect(find.byType(BackButton), findsNothing);
      expect(find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(DarkModeSwitcher)), findsOneWidget);
    });
  });

  group('held-out launch animation', () {
    testWidgets('on launch the screen slides up from a quarter of its height '
        'over 1.8 s (easeOutQuart), without any fade', (tester) async {
      await pumpApp(tester, screen: const Size(450, 900));
      final screen = find.byType(Scaffold);

      // The initial route is added, not pushed: fully opaque at once
      expect(
        tester
            .widget<FadeTransition>(find
                .ancestor(
                    of: find.byType(MainScreen),
                    matching: find.byType(FadeTransition))
                .first)
            .opacity
            .value,
        1.0,
      );
      expect(tester.getTopLeft(screen).dy, moreOrLessEquals(0.25 * 900));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        tester.getTopLeft(screen).dy,
        moreOrLessEquals(
          0.25 * 900 * (1 - Curves.easeOutQuart.transform(0.25)),
          epsilon: 1e-6,
        ),
      );
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        tester.getTopLeft(screen).dy,
        moreOrLessEquals(
          0.25 * 900 * (1 - Curves.easeOutQuart.transform(0.5)),
          epsilon: 1e-6,
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.getTopLeft(screen).dy, moreOrLessEquals(0, epsilon: 1e-6));
      await tester.pumpAndSettle();
    });

    testWidgets('the logo waits for a quarter of the animation, then slides '
        'up from 65% of its height (ease)', (tester) async {
      await pumpApp(tester, screen: const Size(450, 900));
      SlideTransition logoSlide() => tester.widget<SlideTransition>(
            find
                .ancestor(
                    of: find.byType(SvgPicture),
                    matching: find.byType(SlideTransition))
                .first,
          );

      expect(logoSlide().position.value, const Offset(0, 0.65));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      expect(logoSlide().position.value.dy, moreOrLessEquals(0.65));
      // half way through the remaining three quarters
      await tester.pump(const Duration(milliseconds: 675));
      expect(
        logoSlide().position.value.dy,
        moreOrLessEquals(0.65 * (1 - Curves.ease.transform(0.5)), epsilon: 1e-6),
      );
      await tester.pump(const Duration(milliseconds: 675));
      expect(logoSlide().position.value.dy, moreOrLessEquals(0, epsilon: 1e-9));
      await tester.pumpAndSettle();
    });

    testWidgets('MainScreen() without the flag does not animate at all',
        (tester) async {
      await pumpHost(tester, MainScreen());

      expect(tester.getTopLeft(find.byType(Scaffold)), Offset.zero);
      final slides = tester.widgetList<SlideTransition>(find.ancestor(
        of: find.byType(SvgPicture),
        matching: find.byType(SlideTransition),
      ));
      for (final slide in slides) {
        expect(slide.position.value, Offset.zero);
      }
      expect(MainScreen().startingAnimation, isFalse);
    });
  });

  group('held-out completion screen', () {
    final quote = Quote(body: 'Breathe.', author: 'Someone Wise');

    testWidgets('shows the illustration, the quote in curly quotes and '
        'italics, its author, and HOME', (tester) async {
      await pumpHost(tester, CompletionScreen(quote: quote));

      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, 'assets/images/c1.png');

      final body = tester.widget<Text>(find.text('“Breathe.”'));
      expect(body.textAlign, TextAlign.center);
      expect(body.style!.fontStyle, FontStyle.italic);
      // headline6 of the theme: Varela Round, foreground at 75%
      expect(body.style!.fontSize, 20);
      expect(hex(body.style!.color!.toARGB32()), hex(0xBF111015));

      final author = tester.widget<Text>(find.text('Someone Wise'));
      expect(author.textAlign, TextAlign.right);
      // subtitle1 of the theme
      expect(author.style!.fontSize, 18);
      expect(author.style!.fontWeight, FontWeight.w600);
      expect(hex(author.style!.color!.toARGB32()), hex(bgDarkArgb));

      expect(find.text('HOME'), findsOneWidget);
      expect(find.byType(DarkModeSwitcher), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('stacks image, quote, 12, author, 36, button, with 48 of '
        'padding on both sides', (tester) async {
      await pumpHost(tester, CompletionScreen(quote: quote));

      final body = find.text('“Breathe.”');
      final author = find.text('Someone Wise');
      final button = find.widgetWithText(TextButton, 'HOME');
      expect(tester.getTopLeft(body).dy,
          moreOrLessEquals(tester.getBottomLeft(find.byType(Image)).dy));
      expect(tester.getTopLeft(author).dy - tester.getBottomLeft(body).dy,
          moreOrLessEquals(12));
      expect(tester.getTopLeft(button).dy - tester.getBottomLeft(author).dy,
          moreOrLessEquals(36));
      final column = find.ancestor(of: body, matching: find.byType(Column)).first;
      expect(tester.getRect(column).left, greaterThanOrEqualTo(48));
      expect(tester.getRect(column).right, lessThanOrEqualTo(450 - 48));
    });

    testWidgets('HOME replaces it with a main screen that does not replay '
        'the launch animation, fading over 800 ms', (tester) async {
      await pumpHost(tester, CompletionScreen(quote: quote));

      await tester.tap(find.text('HOME'));
      await tester.pump();
      await tester.pump();
      final main = find.byType(MainScreen);
      expect(tester.widget<MainScreen>(main).startingAnimation, isFalse);
      double fade() => tester
          .widget<FadeTransition>(find
              .ancestor(of: main, matching: find.byType(FadeTransition))
              .first)
          .opacity
          .value;
      await tester.pump(const Duration(milliseconds: 400));
      expect(fade(),
          moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6));
      expect(find.byType(CompletionScreen), findsOneWidget);
      await finishTransition(tester, 400);
      await tester.pump();

      expect(find.byType(CompletionScreen, skipOffstage: false), findsNothing);
      expect(navigatorOf(tester).canPop(), isFalse);
      expect(tester.getTopLeft(find.byType(Scaffold)), Offset.zero);
      await tester.pumpAndSettle();
    });

    testWidgets('the theme switcher works here too', (tester) async {
      final container =
          await pumpHost(tester, CompletionScreen(quote: quote));

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pumpAndSettle();

      expect(container.read(appStateProvider).isDarkMode, isTrue);
      expect(
        hex(Theme.of(tester.element(find.byType(CompletionScreen)))
            .scaffoldBackgroundColor
            .toARGB32()),
        hex(bgDarkArgb),
      );
      final body = tester.widget<Text>(find.text('“Breathe.”'));
      expect(hex(body.style!.color!.toARGB32()), hex(0xBFE7E7E8));
    });
  });

  group('held-out about screen', () {
    late RecordingLauncher launcher;
    late UrlLauncherPlatform previous;

    setUp(() {
      previous = UrlLauncherPlatform.instance;
      launcher = RecordingLauncher();
      UrlLauncherPlatform.instance = launcher;
    });

    tearDown(() => UrlLauncherPlatform.instance = previous);

    testWidgets('shows the app name, the blurb and its three links',
        (tester) async {
      await pumpHost(tester, const AboutScreen());

      final title = tester.widget<Text>(find.text('justBreathe'));
      // headline5 of the theme: Montserrat medium in the accent, 24 px
      final titleStyle = DefaultTextStyle.of(tester.element(find.text('justBreathe')))
          .style
          .merge(title.style);
      expect(titleStyle.fontFamily, startsWith('Montserrat'));
      expect(titleStyle.fontSize, 24);
      expect(titleStyle.fontWeight, FontWeight.w500);
      expect(hex(titleStyle.color!.toARGB32()), hex(lightAccentArgb));

      const blurb = 'A minimal meditation app. \n'
          "There's no paid courses and no subscriptions.\n"
          "It's just you, the mind, and the breath.";
      expect(tester.widget<Text>(find.text(blurb)).textAlign, TextAlign.center);
      // body text of the theme: 13 px Varela Round
      final blurbStyle =
          DefaultTextStyle.of(tester.element(find.text(blurb))).style;
      expect(blurbStyle.fontSize, 13);
      expect(blurbStyle.fontFamily, startsWith('Varela'));

      expect(find.widgetWithText(TextButton, 'Website'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Attributions'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Contact'), findsOneWidget);
      expect(find.byType(TextButton), findsNWidgets(3));
      expect(find.byType(DarkModeSwitcher), findsNothing);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('layout: title, 12, blurb, website, 12, then attributions '
        'and contact side by side, all centred', (tester) async {
      await pumpHost(tester, const AboutScreen());

      final title = find.text('justBreathe');
      final blurb = find.textContaining('A minimal meditation app');
      final website = find.widgetWithText(TextButton, 'Website');
      final attributions = find.widgetWithText(TextButton, 'Attributions');
      final contact = find.widgetWithText(TextButton, 'Contact');

      expect(tester.getCenter(title).dx, moreOrLessEquals(225, epsilon: 0.5));
      expect(tester.getTopLeft(blurb).dy - tester.getBottomLeft(title).dy,
          moreOrLessEquals(12));
      expect(tester.getTopLeft(website).dy,
          moreOrLessEquals(tester.getBottomLeft(blurb).dy));
      expect(
        tester.getTopLeft(attributions).dy - tester.getBottomLeft(website).dy,
        moreOrLessEquals(12),
      );
      expect(tester.getTopLeft(contact).dy, tester.getTopLeft(attributions).dy);
      expect(tester.getTopLeft(contact).dx, tester.getTopRight(attributions).dx);
      expect(
        (tester.getTopLeft(attributions).dx + tester.getTopRight(contact).dx) / 2,
        moreOrLessEquals(225, epsilon: 0.5),
      );
    });

    testWidgets('Website opens https://justbreathe.lising.ca', (tester) async {
      await pumpHost(tester, const AboutScreen());

      await tester.tap(find.text('Website'));
      await tester.pump();
      await tester.idle();

      expect(launcher.asked, ['https://justbreathe.lising.ca']);
      expect(launcher.launched, ['https://justbreathe.lising.ca']);
    });

    testWidgets('Contact opens a mail to the developer with the subject '
        'justBreathe', (tester) async {
      await pumpHost(tester, const AboutScreen());

      await tester.tap(find.text('Contact'));
      await tester.pump();
      await tester.idle();

      const mailto =
          'mailto:jethro.lorenzo.lising@gmail.com?subject=justBreathe';
      expect(launcher.asked, [mailto]);
      expect(launcher.launched, [mailto]);
    });

    testWidgets('does not launch what the device cannot open', (tester) async {
      launcher.can = false;
      await pumpHost(tester, const AboutScreen());

      await tester.tap(find.text('Website'));
      await tester.pump();
      await tester.idle();
      await tester.tap(find.text('Contact'));
      await tester.pump();
      await tester.idle();

      expect(launcher.asked, hasLength(2));
      expect(launcher.launched, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Attributions opens the licence page', (tester) async {
      await pumpHost(tester, const AboutScreen());

      await tester.tap(find.text('Attributions'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(LicensePage), findsOneWidget);
    });

    testWidgets('the bottom bar holds a down arrow that closes the screen',
        (tester) async {
      await pumpHost(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  PageRoutes.fade(() => const AboutScreen(), milliseconds: 100),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);

      final bar = find.byType(BottomAppBar);
      expect(
        find.descendant(of: bar, matching: find.byIcon(Feather.arrow_down)),
        findsOneWidget,
      );
      // bottomAppBarTheme: scaffold colour, flat
      final shape = tester.widget<PhysicalShape>(
          find.descendant(of: bar, matching: find.byType(PhysicalShape)).first);
      expect(hex(shape.color.toARGB32()), hex(fgDarkArgb));
      expect(shape.elevation, 0);
      // Flutter 1.22's BottomAppBar was exactly as tall as its child
      expect(tester.getSize(bar).height, 48);

      await tester.tap(find.byIcon(Feather.arrow_down));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('held-out session screen', () {
    testWidgets('has the theme switcher in a bar with no back button, the '
        'timer in the upper half and END in the lower half', (tester) async {
      await pumpHost(tester, const MeditationScreen(),
          screen: const Size(450, 900));
      await tester.pump(tick);

      expect(find.byType(BackButton), findsNothing);
      expect(
        find.descendant(
            of: find.byType(AppBar), matching: find.byType(DarkModeSwitcher)),
        findsOneWidget,
      );
      // Column(Expanded(ring), Flexible(END)): the body below the 56 px bar
      // is split in two equal flex shares
      const bodyTop = 56.0, bodyHeight = 900 - 56.0;
      final ring = tester.getRect(find.byType(CountdownCircle));
      expect(ring.height, moreOrLessEquals(bodyHeight / 2));
      final end = tester.getRect(find.widgetWithText(TextButton, 'END'));
      // the leftover of END's share is split above and below the column
      final leftover = bodyHeight / 2 - end.height;
      expect(ring.top, moreOrLessEquals(bodyTop + leftover / 2));
      expect(end.top, moreOrLessEquals(ring.bottom));
      expect(end.center.dx, moreOrLessEquals(225));
    });

    testWidgets('END reads in the language of the device, upper-cased',
        (tester) async {
      await pumpHost(tester, const MeditationScreen(),
          locale: const Locale('fr', 'CA'));
      expect(find.text('TERMINER'), findsOneWidget);
      expect(find.text('END'), findsNothing);
    });
  });

  group('held-out theme switcher', () {
    testWidgets('is a 28 px icon in the accent of the current theme, with 24 '
        'of padding all round', (tester) async {
      final container = await pumpHost(tester, const MeditationScreen());

      var icon = tester.widget<Icon>(find.descendant(
          of: find.byType(SunAndMoonSwitcher), matching: find.byType(Icon)));
      expect(icon.icon, Ionicons.ios_sunny);
      expect(icon.size, 28.0);
      expect(hex(icon.color!.toARGB32()), hex(lightAccentArgb));
      final padded = find
          .ancestor(
              of: find.byType(SunAndMoonSwitcher),
              matching: find.byType(Container))
          .first;
      // 28 + 2 x 24 wide; an app bar squeezes its actions to the 56 px
      // toolbar, where the glyph ends up vertically centred
      expect(tester.getSize(padded), const Size(76, 56));
      expect(tester.getRect(padded).topRight, const Offset(450, 0));
      expect(tester.getCenter(find.byType(SunAndMoonSwitcher)),
          const Offset(450 - 38, 28));

      container.read(appStateProvider.notifier).toggleDarkMode();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      icon = tester.widget<Icon>(find.descendant(
          of: find.byType(SunAndMoonSwitcher), matching: find.byType(Icon)));
      expect(icon.icon, Ionicons.ios_moon);
      expect(icon.size, 28.0);
      expect(hex(icon.color!.toARGB32()), hex(accentArgb));
    });

    testWidgets('on its own it is a 76 px square pinned to the top right',
        (tester) async {
      await pumpHost(tester, const Scaffold(body: DarkModeSwitcher()));

      final padded = find
          .ancestor(
              of: find.byType(SunAndMoonSwitcher),
              matching: find.byType(Container))
          .first;
      expect(tester.getRect(padded), const Rect.fromLTWH(450 - 76, 0, 76, 76));
      expect(tester.getRect(find.byType(Icon)),
          const Rect.fromLTWH(450 - 24 - 28, 24, 28, 28));
    });

    testWidgets('reacts to a tap anywhere in its padding, not only on the '
        'glyph (HitTestBehavior.opaque)', (tester) async {
      final container = await pumpHost(tester, const MeditationScreen());
      final area = tester.getRect(find.byType(DarkModeSwitcher));

      // just inside the top right corner of the screen, far from the glyph
      await tester.tapAt(area.topRight + const Offset(-3, 3));
      await tester.pump();
      expect(container.read(appStateProvider).isDarkMode, isTrue);

      await tester.tapAt(area.topRight + const Offset(-70, 3));
      await tester.pump();
      expect(container.read(appStateProvider).isDarkMode, isFalse);
    });

    testWidgets('only flips the theme: the other settings are untouched',
        (tester) async {
      final container = await pumpHost(
        tester,
        const MeditationScreen(),
        state: AppState(
          isZenMode: true,
          playSounds: true,
          duration: const Duration(minutes: 45),
        ),
      );

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pump();

      final state = container.read(appStateProvider);
      expect(state.isDarkMode, isTrue);
      expect(state.isZenMode, isTrue);
      expect(state.playSounds, isTrue);
      expect(state.duration, const Duration(minutes: 45));
    });
  });

  group('held-out settings card', () {
    Future<void> pumpCard(WidgetTester tester, SettingsCard card) {
      return pumpHost(
        tester,
        Scaffold(body: Center(child: SizedBox(width: 400, child: card))),
      );
    }

    testWidgets('defaults to a flat row with square corners', (tester) async {
      final card = SettingsCard(
        leading: const SizedBox(width: 10, height: 10),
        title: const Text('title'),
        trailing: const SizedBox(width: 30, height: 10),
      );
      expect(card.isFlat, isTrue);
      expect(card.start, isFalse);
      expect(card.end, isFalse);
      await pumpCard(tester, card);

      expect(settingsDecoration(tester, 'title').borderRadius,
          BorderRadius.zero);
    });

    testWidgets('start and end round the top and bottom by 20 when not flat, '
        'and are ignored when flat', (tester) async {
      await pumpCard(
        tester,
        SettingsCard(
          leading: const SizedBox(),
          title: const Text('title'),
          trailing: const SizedBox(),
          isFlat: false,
          start: true,
        ),
      );
      expect(settingsDecoration(tester, 'title').borderRadius,
          const BorderRadius.vertical(top: Radius.circular(20)));

      await pumpCard(
        tester,
        SettingsCard(
          leading: const SizedBox(),
          title: const Text('title'),
          trailing: const SizedBox(),
          isFlat: false,
          start: true,
          end: true,
        ),
      );
      expect(settingsDecoration(tester, 'title').borderRadius,
          BorderRadius.circular(20));

      await pumpCard(
        tester,
        SettingsCard(
          leading: const SizedBox(),
          title: const Text('title'),
          trailing: const SizedBox(),
          start: true,
          end: true,
        ),
      );
      expect(settingsDecoration(tester, 'title').borderRadius,
          BorderRadius.zero);
    });

    testWidgets('lays out leading, 21, title over subtitle, 12, trailing '
        'inside 32 x 24 of padding', (tester) async {
      await pumpCard(
        tester,
        SettingsCard(
          leading: const SizedBox(key: ValueKey('lead'), width: 10, height: 10),
          title: const SizedBox(key: ValueKey('title'), width: 50, height: 20),
          subtitle: const SizedBox(key: ValueKey('sub'), width: 40, height: 16),
          trailing: const SizedBox(key: ValueKey('trail'), width: 30, height: 10),
        ),
      );
      final card = tester.getRect(find.byType(SettingsCard));
      final lead = tester.getRect(find.byKey(const ValueKey('lead')));
      final title = tester.getRect(find.byKey(const ValueKey('title')));
      final sub = tester.getRect(find.byKey(const ValueKey('sub')));
      final trail = tester.getRect(find.byKey(const ValueKey('trail')));

      expect(card.width, 400);
      expect(card.height, 24 + 36 + 24);
      expect(lead.left - card.left, 32);
      expect(title.left - lead.right, 21);
      expect(sub.left, title.left);
      expect(sub.top, title.bottom);
      expect(card.right - trail.right, 32);
      // the title column takes all the room left, 12 short of the trailing
      expect(trail.left, card.right - 32 - 30);
      expect(lead.center.dy, card.center.dy);
      expect(trail.center.dy, card.center.dy);
    });
  });

  group('held-out page routes', () {
    Future<void> pumpLauncher(
        WidgetTester tester, Route<void> Function() route) async {
      await pumpHost(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(route()),
              child: const Text('go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump();
    }

    const page = Text('page', key: ValueKey('page'));
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(find
            .ancestor(of: find.byKey(const ValueKey('page')), matching: find.byType(FadeTransition))
            .first)
        .opacity
        .value;

    testWidgets('fade lasts 1.8 s by default and eases in (quart)',
        (tester) async {
      await pumpLauncher(tester, () => PageRoutes.fade(() => page));

      expect(opacity(tester), 0.0);
      for (final ms in [450, 900, 1350]) {
        await tester.pump(const Duration(milliseconds: 450));
        expect(
          opacity(tester),
          moreOrLessEquals(Curves.easeInQuart.transform(ms / 1800), epsilon: 1e-6),
        );
      }
      await tester.pump(const Duration(milliseconds: 450));
      expect(opacity(tester), 1.0);
      await tester.pumpAndSettle();
    });

    testWidgets('fade takes the duration it is given, and fades back out the '
        'same way when popped', (tester) async {
      await pumpLauncher(
          tester, () => PageRoutes.fade(() => page, milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(tester),
          moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6));
      await finishTransition(tester, 100);
      expect(opacity(tester), 1.0);

      // reverseCurve is easeInQuart too: applied to the falling value
      navigatorOf(tester).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        opacity(tester),
        moreOrLessEquals(Curves.easeInQuart.transform(0.5), epsilon: 1e-6),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('page')), findsNothing);
    });

    testWidgets('zoneIn shrinks the page from 2.05x over 770 ms '
        '(easeInOutQuart)', (tester) async {
      await pumpLauncher(tester, () => PageRoutes.zoneIn(() => page));
      double scale() => tester
          .widget<ScaleTransition>(find
              .ancestor(of: find.byKey(const ValueKey('page')), matching: find.byType(ScaleTransition))
              .first)
          .scale
          .value;

      expect(scale(), 2.05);
      await tester.pump(const Duration(milliseconds: 385));
      expect(
        scale(),
        moreOrLessEquals(
          2.05 - 1.05 * Curves.easeInOutQuart.transform(0.5),
          epsilon: 1e-6,
        ),
      );
      await tester.pump(const Duration(milliseconds: 385));
      expect(scale(), 1.0);
      await tester.pumpAndSettle();
    });

    testWidgets('zoneIn scales its duration argument by 2200 ms',
        (tester) async {
      await pumpLauncher(tester, () => PageRoutes.zoneIn(() => page, 0.1));
      double scale() => tester
          .widget<ScaleTransition>(find
              .ancestor(of: find.byKey(const ValueKey('page')), matching: find.byType(ScaleTransition))
              .first)
          .scale
          .value;

      await tester.pump(const Duration(milliseconds: 110));
      expect(
        scale(),
        moreOrLessEquals(
          2.05 - 1.05 * Curves.easeInOutQuart.transform(0.5),
          epsilon: 1e-6,
        ),
      );
      await tester.pump(const Duration(milliseconds: 110));
      expect(scale(), 1.0);
      await tester.pumpAndSettle();
    });

    test('the routes carry their type argument and are opaque page routes',
        () {
      final route = PageRoutes.fade<int>(() => page, milliseconds: 5);
      expect(route, isA<PageRoute<int>>());
      expect((route as PageRoute<int>).opaque, isTrue);
      expect(route.transitionDuration, const Duration(milliseconds: 5));
      expect(PageRoutes.kDefaultDuration, .35);
      expect(
        (PageRoutes.slide<void>(() => page) as PageRoute<void>).transitionDuration,
        const Duration(milliseconds: 1800),
      );
    });
  });
}
