import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_breathe/constants/theme.dart';

import 'helpers/fake_http.dart';

/// Runs before every test file: keeps the whole suite off the network, and
/// loads the fonts of the app up front.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The main screen shows remote photos; serve them a blank image instead
  HttpOverrides.global = FakeImageHttpOverrides();
  // The fonts are bundled in `google_fonts/`, they must never be downloaded
  GoogleFonts.config.allowRuntimeFetching = false;
  await _loadBundledFonts();
  await testMain();
}

/// Loads the fonts of the app before any test starts.
///
/// Left to itself, a font finishes loading at some point during the first
/// test that shows text, which then asks every text on screen to lay itself
/// out again: a frame the test never asked for and may not get to see.
Future<void> _loadBundledFonts() async {
  var announcements = 0;
  void countAnnouncement() => announcements++;
  final systemFonts = TestWidgetsFlutterBinding.instance.systemFonts;
  systemFonts.addListener(countAnnouncement);

  // Building the themes requests every font the app uses
  lightTheme;
  darkTheme;
  await GoogleFonts.pendingFonts();

  // The engine then announces each newly loaded font: wait for these
  // announcements to stop coming
  int seen;
  do {
    seen = announcements;
    await Future<void>.delayed(const Duration(milliseconds: 50));
  } while (announcements != seen);
  systemFonts.removeListener(countAnnouncement);
}
