import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/constants/ui.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:just_breathe/widgets/dark_mode_switcher.dart';

import 'helpers/test_app.dart';

void main() {
  group('the app', () {
    testWidgets('opens on the main screen, in light mode', (tester) async {
      await pumpRealApp(tester);
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
          appTitle);
      expect(
        Theme.of(tester.element(find.byType(MainScreen)))
            .scaffoldBackgroundColor,
        fgDark,
      );
    });

    testWidgets('speaks the language of the device', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'CA')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await pumpRealApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      expect(find.text('Mode zen'), findsOneWidget);
      expect(find.text('DÉBUTER'), findsOneWidget);
    });

    testWidgets('scales its 450 wide design down to fit a phone',
        (tester) async {
      await pumpRealApp(tester);
      await tester.pumpAndSettle();

      final screen = tester.renderObject<RenderBox>(find.byType(MainScreen));
      // Laid out as if the phone were 450 wide...
      expect(screen.size.width, 450);
      // ...and then shrunk to the 390 it really has
      final onScreen = tester.getRect(find.byType(MainScreen));
      expect(onScreen.width, moreOrLessEquals(phoneSize.width));
      expect(onScreen.height, moreOrLessEquals(phoneSize.height));
    });

    testWidgets('does not scale on a screen as wide as its design',
        (tester) async {
      await pumpRealApp(tester, screen: designSize);
      await tester.pumpAndSettle();

      final screen = tester.renderObject<RenderBox>(find.byType(MainScreen));
      expect(screen.size, designSize);
      expect(tester.getRect(find.byType(MainScreen)).size, designSize);
    });

    testWidgets('goes from the main screen into a session and back',
        (tester) async {
      final gong = GongCounter();
      await pumpRealApp(tester, gong: gong);
      await tester.pumpAndSettle();

      // Pick a mode and begin
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BEGIN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BEGIN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The default session: a silent five minute countdown
      expect(find.byType(MeditationScreen), findsOneWidget);
      expect(find.byType(CountdownCircle), findsOneWidget);
      expect(find.text('04:59'), findsOneWidget);
      expect(gong.count, 0);

      // Give up
      await tester.tap(find.text('END'));
      await tester.pumpAndSettle();

      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.byType(MeditationScreen), findsNothing);
      expect(find.text('Free'), findsOneWidget);
    });

    testWidgets('keeps dark mode on from one screen to the next',
        (tester) async {
      await pumpRealApp(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DarkModeSwitcher));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BEGIN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BEGIN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        Theme.of(tester.element(find.byType(MeditationScreen)))
            .scaffoldBackgroundColor,
        bgDark,
      );
    });
  });
}
