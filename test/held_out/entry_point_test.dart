// Held-out: what `main()` sets up (HEAD:lib/main.dart, HEAD:lib/utils/utils.dart)
// and the assets the original referenced by path.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/main.dart' as app;
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/utils/sound.dart';
import 'package:just_breathe/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  group('held-out entry point', () {
    testWidgets('main() locks the app to portrait, then runs MyApp inside a '
        'ProviderScope, on the main screen with its launch animation',
        (tester) async {
      useScreen(tester, designScreen);
      final orientations = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            orientations.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      app.main();
      // the app only starts once the orientation call has returned
      await tester.idle();
      await tester.pump();

      expect(orientations, [
        ['DeviceOrientation.portraitUp'],
      ]);
      expect(
        find.ancestor(
          of: find.byType(app.MyApp),
          matching: find.byType(ProviderScope),
        ),
        findsOneWidget,
      );
      final main = tester.widget<MainScreen>(find.byType(MainScreen));
      expect(main.startingAnimation, isTrue);
      final material = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(material.title, 'justBreathe');
      expect(material.themeMode, ThemeMode.light);
      await tester.pumpAndSettle();
    });

    testWidgets('an unknown route name is not served by onGenerateRoute',
        (tester) async {
      await pumpApp(tester);
      final material = tester.widget<MaterialApp>(find.byType(MaterialApp));

      expect(
        material.onGenerateRoute!(const RouteSettings(name: '/')),
        isA<PageRoute<dynamic>>(),
      );
      expect(
        material.onGenerateRoute!(const RouteSettings(name: '/about')),
        isNull,
      );
      await tester.pumpAndSettle();
    });
  });

  group('held-out licences and assets', () {
    testWidgets('loadLicenses registers the two fonts and the illustration',
        (tester) async {
      late List<LicenseEntry> entries;
      await tester.runAsync(() async {
        loadLicenses();
        entries = await LicenseRegistry.licenses.toList();
      });
      LicenseEntry of(String package) =>
          entries.lastWhere((entry) => entry.packages.contains(package));
      String text(LicenseEntry entry) =>
          entry.paragraphs.map((paragraph) => paragraph.text).join('\n');

      expect(text(of('Varela Round Font')), contains('SIL OPEN FONT LICENSE'));
      expect(text(of('Montserrat')), contains('SIL OPEN FONT LICENSE'));
      expect(text(of('Illustration by Ouch.pics')), 'https://icons8.com');
    });

    testWidgets('the gong, the lotus and the illustration are bundled at the '
        'paths the original used', (tester) async {
      await tester.runAsync(() async {
        // HEAD timer_countdown.dart: Audio("assets/audio/gong.mp3")
        final gong = await rootBundle.load('assets/audio/gong.mp3');
        expect(gong.lengthInBytes, greaterThan(1000));
        final lotus = await rootBundle.loadString('assets/images/lotus.svg');
        expect(lotus, contains('<svg'));
        final picture = await rootBundle.load('assets/images/c1.png');
        expect(picture.lengthInBytes, greaterThan(1000));
      });
    });

    test('the app plays the real gong unless told otherwise', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(gongProvider), same(playGong));
    });
  });
}
