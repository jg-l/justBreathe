import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSwitch;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_breathe/main.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/settings_card.dart';

// Runs the real app on a device or simulator, real plugins included:
//
//   flutter test integration_test -d <device id>
//
// Unlike the tests in `test/`, this really plays the gong.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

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
    await tester.pumpAndSettle();
  }

  /// The session screen never settles: it ticks and animates all along, and
  /// waiting for it to settle means sitting through the whole session
  Future<void> watchSession(WidgetTester tester, Duration duration) async {
    const step = Duration(milliseconds: 100);
    for (var elapsed = Duration.zero; elapsed < duration; elapsed += step) {
      await tester.pump(step);
    }
  }

  Future<void> begin(WidgetTester tester) async {
    await tester.ensureVisible(find.text('BEGIN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BEGIN'));
  }

  testWidgets('runs a zen session, then a timed one, with sounds on',
      (tester) async {
    await tester.pumpWidget(ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);

    // A zen session with the gong
    await tapVisible(tester, find.text('Free'));
    await tapVisible(tester, switchOf('Play Sounds'));
    await tapVisible(tester, switchOf('Zen Mode'));
    await begin(tester);

    await watchSession(tester, const Duration(seconds: 5));
    expect(find.byType(MeditationScreen), findsOneWidget);
    expect(find.byType(CupertinoBreathe), findsOneWidget);

    await tester.tap(find.text('END'));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);

    // The settings are remembered: back to a plain countdown, in dark mode
    await tester.tap(find.byType(DarkModeSwitcher));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Free'));
    await tapVisible(tester, switchOf('Zen Mode'));
    await begin(tester);

    await watchSession(tester, const Duration(seconds: 4));
    expect(find.byType(CountdownCircle), findsOneWidget);
    expect(find.textContaining(RegExp(r'^04:5\d$')), findsOneWidget);

    await tester.tap(find.text('END'));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);
  });
}
