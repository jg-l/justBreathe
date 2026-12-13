import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_breathe/constants/theme.dart';
import 'package:just_breathe/constants/ui.dart';
import 'package:just_breathe/providers/settings_provider.dart';
import 'package:just_breathe/utils/utils.dart';
import 'package:just_breathe/pages_routes.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'generated/l10n.dart';

void main() {
  loadLicenses();
  // Ensure services are loaded before the widgets get loaded
  WidgetsFlutterBinding.ensureInitialized();
  // Restrict device orientiation to portraitUp
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((_) {
    runApp(
      ProviderScope(
        child: MyApp(),
      ),
    );
  });
}

/// The width the app takes on a screen that is [screenWidth] wide: all of it
/// up to 1200, a 1200 wide column in the middle beyond that, and a column
/// that grows again with the screen from 2460 up.
double shownWidth(double screenWidth) {
  if (screenWidth >= 2460) return 1200 + (screenWidth - 2460);
  if (screenWidth > 1200) return 1200;
  return screenWidth;
}

/// The width the UI is laid out at before being scaled to its [shownWidth],
/// or null when it is laid out at that width directly.
///
/// Phones narrower than 450 are scaled down from a 450 wide design, the two
/// tablet ranges are scaled up from their lower bound, and screens from 2460
/// up are scaled up from the 1200 wide column.
double? scaledDesignWidth(double screenWidth) {
  if (screenWidth < 450) return 450;
  if (screenWidth >= 800 && screenWidth < 1000) return 800;
  if (screenWidth >= 1000 && screenWidth < 1200) return 1000;
  if (screenWidth >= 2460) return 1200;
  return null;
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final _appState = ref.watch(appStateProvider);
        return MaterialApp(
          localizationsDelegates: [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          builder: (context, widget) {
            final screen = MediaQuery.of(context);
            final width = shownWidth(screen.size.width);
            return Stack(
              alignment: Alignment.topCenter,
              children: [
                // Fills the sides of the screen when it is wider than the app
                Container(color: isDark(context) ? bgDark : fgDark),
                SizedBox(
                  width: width,
                  height: screen.size.height,
                  child: MediaQuery(
                    data: screen.copyWith(
                      size: Size(width, screen.size.height),
                    ),
                    child: ResponsiveScaledBox(
                      width: scaledDesignWidth(screen.size.width),
                      child: widget!,
                    ),
                  ),
                ),
              ],
            );
          },
          title: appTitle,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          onGenerateRoute: (settings) {
            if (settings.name == '/') {
              return PageRoutes.fade(() => MainScreen(
                    startingAnimation: true,
                  ));
            }
            return null;
          },
        );
      },
    );
  }
}
