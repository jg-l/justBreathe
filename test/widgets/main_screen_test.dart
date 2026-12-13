import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/settings_card.dart';

import '../helpers/test_app.dart';

/// Opens (or closes) the settings of the first breathing mode
Future<void> tapFreeMode(WidgetTester tester) async {
  await tester.tap(find.text('Free'));
  await tester.pumpAndSettle();
}

/// The switch of the setting called [label]
Finder switchOf(String label) {
  return find.descendant(
    of: find.widgetWithText(SettingsCard, label),
    matching: find.byType(CupertinoSwitch),
  );
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  group('main screen', () {
    testWidgets('lists the breathing modes', (tester) async {
      await pumpInApp(tester, MainScreen());
      await tester.pumpAndSettle();

      expect(find.byType(BreatheModeCard2), findsNWidgets(3));
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Box'), findsOneWidget);
      expect(find.text('Wim Hof'), findsOneWidget);
    });

    testWidgets('keeps the settings folded away at first', (tester) async {
      await pumpInApp(tester, MainScreen());
      await tester.pumpAndSettle();

      expect(find.byType(SettingsCard), findsNothing);
      expect(find.text('BEGIN'), findsNothing);
    });

    testWidgets('unfolds the settings of a mode when it is tapped',
        (tester) async {
      await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);

      expect(find.byType(SettingsCard), findsNWidgets(3));
      expect(find.text('Duration'), findsOneWidget);
      expect(find.text('Play Sounds'), findsOneWidget);
      expect(find.text('Zen Mode'), findsOneWidget);
      expect(find.text('BEGIN'), findsOneWidget);
    });

    testWidgets('folds them again on a second tap', (tester) async {
      await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);
      await tapFreeMode(tester);

      expect(find.byType(SettingsCard), findsNothing);
      expect(find.text('BEGIN'), findsNothing);
    });

    testWidgets('shows the current settings', (tester) async {
      await pumpInApp(
        tester,
        MainScreen(),
        state: AppState(
          duration: const Duration(minutes: 45),
          playSounds: true,
        ),
      );
      await tapFreeMode(tester);

      expect(find.text('45 minutes'), findsOneWidget);
      expect(
        tester.widget<CupertinoSwitch>(switchOf('Play Sounds')).value,
        isTrue,
      );
      expect(
        tester.widget<CupertinoSwitch>(switchOf('Zen Mode')).value,
        isFalse,
      );
    });

    testWidgets('turns zen mode on and off with its switch', (tester) async {
      final container = await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);

      await tapVisible(tester, switchOf('Zen Mode'));
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).isZenMode, isTrue);
      expect(
        tester.widget<CupertinoSwitch>(switchOf('Zen Mode')).value,
        isTrue,
      );

      await tapVisible(tester, switchOf('Zen Mode'));
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).isZenMode, isFalse);
    });

    testWidgets('turns the sounds on with their switch', (tester) async {
      final container = await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);

      await tapVisible(tester, switchOf('Play Sounds'));
      await tester.pumpAndSettle();

      expect(container.read(appStateProvider).playSounds, isTrue);
      expect(container.read(appStateProvider).isZenMode, isFalse);
    });

    testWidgets('offers every preset duration and remembers the chosen one',
        (tester) async {
      final container = await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);

      await tapVisible(tester, find.text('5 minutes'));
      await tester.pumpAndSettle();
      for (final minutes in [5, 10, 15, 20, 30, 45, 60, 120]) {
        expect(find.text('$minutes minutes'), findsWidgets);
      }

      await tester.tap(find.text('20 minutes').last);
      await tester.pumpAndSettle();

      expect(
        container.read(appStateProvider).duration,
        const Duration(minutes: 20),
      );
      expect(find.text('20 minutes'), findsOneWidget);
      expect(find.text('5 minutes'), findsNothing);
    });

    testWidgets('begins a session with the chosen settings', (tester) async {
      await pumpInApp(tester, MainScreen());
      await tapFreeMode(tester);
      await tapVisible(tester, switchOf('Zen Mode'));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('BEGIN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(find.byType(CupertinoBreathe), findsOneWidget);
    });
  });

  group('dark mode switcher', () {
    testWidgets('shows a sun in light mode and a moon in dark mode',
        (tester) async {
      await pumpInApp(tester, MainScreen());
      await tester.pumpAndSettle();
      expect(find.byIcon(Ionicons.ios_sunny), findsOneWidget);
      expect(find.byIcon(Ionicons.ios_moon), findsNothing);

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pumpAndSettle();

      expect(find.byIcon(Ionicons.ios_moon), findsOneWidget);
      expect(find.byIcon(Ionicons.ios_sunny), findsNothing);
    });

    testWidgets('switches the whole app between its two themes',
        (tester) async {
      Color background() => Theme.of(tester.element(find.byType(MainScreen)))
          .scaffoldBackgroundColor;

      final container = await pumpInApp(tester, MainScreen());
      await tester.pumpAndSettle();
      expect(background(), fgDark);

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).isDarkMode, isTrue);
      expect(background(), bgDark);

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pumpAndSettle();
      expect(container.read(appStateProvider).isDarkMode, isFalse);
      expect(background(), fgDark);
    });

    testWidgets('is there during a session too', (tester) async {
      final container = await pumpInApp(tester, const MeditationScreen());

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pump();

      expect(container.read(appStateProvider).isDarkMode, isTrue);
    });
  });
}
