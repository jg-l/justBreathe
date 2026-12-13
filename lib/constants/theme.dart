import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// The app's main accent colour
const Color accent = Color(0xFFDB8C39);

// The accent for light themes
const Color lightAccent = Color(0xFFdf984d);

// The primary background color for dark mode;
// Inversely this is the foreground color for light mode
const Color bgDark = Color(0xFF111015);

// The primary background color for light mode;
// Inversely this is the foreground color for dark mode
const Color fgDark = Color(0xFFE7E7E8);

// Surface's are used for Cards and ListTile elements
const Color darkSurface = Color(0xFF29282c);
const Color lightSurface = Color(0xFFf5f5f6);

// Gives TextButton the metrics and accent-coloured label of the FlatButton
// it replaced
TextButtonThemeData _textButtonTheme(Color accent) {
  return TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: accent,
      minimumSize: Size(88.0, 36.0),
      padding: EdgeInsets.symmetric(horizontal: 16.0),
    ),
  );
}

final lightTheme = ThemeData(
  // The app is designed against the Material 2 look
  useMaterial3: false,
  scaffoldBackgroundColor: fgDark,
  appBarTheme: AppBarTheme(
    backgroundColor: fgDark,
    elevation: 0,
  ),
  disabledColor: Color(0xFFd0d0d1),
  bottomAppBarTheme: BottomAppBarThemeData(
    color: fgDark,
    elevation: 0.0,
  ),
  canvasColor: lightSurface,
  colorScheme: ColorScheme.fromSwatch(accentColor: lightAccent),
  textButtonTheme: _textButtonTheme(lightAccent),
  splashColor: Colors.transparent,
  iconTheme: IconThemeData(color: bgDark),
  buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.accent),
  textTheme: TextTheme(
    labelLarge: TextStyle(color: bgDark),
    titleLarge: GoogleFonts.varelaRound(
      color: bgDark.withValues(alpha: 0.75),
    ),
    // Used for the TimerCountdown text
    bodyLarge: GoogleFonts.varelaRound(
      fontSize: 32.0,
      color: bgDark,
    ),
    headlineSmall: GoogleFonts.montserrat(
      color: lightAccent,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: GoogleFonts.varelaRound(
      color: bgDark,
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: GoogleFonts.varelaRound(
      color: bgDark.withValues(alpha: 0.8),
    ),
    headlineMedium: GoogleFonts.varelaRound(
      color: bgDark,
    ),
    displaySmall: GoogleFonts.montserrat(
      color: bgDark,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: GoogleFonts.varelaRound(
      color: bgDark,
      fontSize: 13.0,
    ),
    bodySmall: GoogleFonts.varelaRound(
      color: bgDark,
      fontSize: 13.0,
    ),
  ),
);

final darkTheme = ThemeData(
  useMaterial3: false,
  scaffoldBackgroundColor: bgDark,
  appBarTheme: AppBarTheme(
    backgroundColor: bgDark,
    elevation: 0,
  ),
  bottomAppBarTheme: BottomAppBarThemeData(
    color: bgDark,
    elevation: 0.0,
  ),
  canvasColor: darkSurface,
  colorScheme: ColorScheme.fromSwatch(accentColor: accent),
  textButtonTheme: _textButtonTheme(accent),
  splashColor: Colors.transparent,
  disabledColor: Color(0xFF29282c),
  iconTheme: IconThemeData(color: fgDark),
  buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.accent),
  textTheme: TextTheme(
    labelLarge: TextStyle(color: fgDark),
    titleLarge: GoogleFonts.varelaRound(
      color: fgDark.withValues(alpha: 0.75),
    ),
    headlineSmall: GoogleFonts.montserrat(
      color: accent,
      fontWeight: FontWeight.w500,
    ),
    titleMedium: GoogleFonts.varelaRound(
      color: fgDark,
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: GoogleFonts.varelaRound(
      color: fgDark.withValues(alpha: 0.8),
    ),
    headlineMedium: GoogleFonts.varelaRound(
      color: fgDark,
    ),
    displaySmall: GoogleFonts.montserrat(
      color: accent,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: GoogleFonts.varelaRound(
      color: fgDark,
      fontSize: 13.0,
    ),
    bodyLarge: GoogleFonts.varelaRound(
      fontSize: 32.0,
      color: fgDark,
    ),
    bodySmall: GoogleFonts.varelaRound(
      color: fgDark,
      fontSize: 13.0,
    ),
  ),
);
