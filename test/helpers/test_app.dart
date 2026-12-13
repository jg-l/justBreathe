import 'package:material_ui/material_ui.dart';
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
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/utils/sound.dart';

/// A common phone, in logical pixels. Narrower than the 450 the app is
/// designed at, so the real app scales itself down to fit it.
const Size phoneSize = Size(390, 844);

/// The same phone at the width the app is designed at
const Size designSize = Size(450, 974);

/// Counts the gongs instead of playing them
class GongCounter {
  int count = 0;

  void call() => count++;
}

void _useScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = size * 3.0;
  addTearDown(tester.view.reset);
}

/// Pumps [child] inside the same themes, translations and providers as the
/// real app, but without its entry animation and responsive scaling.
///
/// Returns the container holding the app's state.
Future<ProviderContainer> pumpInApp(
  WidgetTester tester,
  Widget child, {
  AppState? state,
  GongCounter? gong,
  Locale? locale,
}) async {
  _useScreen(tester, designSize);
  final gongCounter = gong ?? GongCounter();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        gongProvider.overrideWithValue(gongCounter.call),
        if (state != null)
          appStateProvider.overrideWith(() => AppStateNotifier(state)),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          return MaterialApp(
            localizationsDelegates: [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            locale: locale,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: ref.watch(appStateProvider).isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
            home: child,
          );
        },
      ),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// Pumps the real app, as `main()` starts it, on a phone sized screen
Future<ProviderContainer> pumpRealApp(
  WidgetTester tester, {
  GongCounter? gong,
  Size screen = phoneSize,
}) async {
  _useScreen(tester, screen);
  final gongCounter = gong ?? GongCounter();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [gongProvider.overrideWithValue(gongCounter.call)],
      child: MyApp(),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// Lets [duration] of real time go by.
///
/// The session timer measures time with a real [Stopwatch], which the fake
/// clock of the test framework has no control over.
Future<void> letRealTimePass(WidgetTester tester, Duration duration) async {
  await tester.runAsync(() => Future<void>.delayed(duration));
}
