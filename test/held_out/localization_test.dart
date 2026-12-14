// Held-out: translations. The .arb files are unchanged from HEAD, so they
// are the specification: every message the app can show must come out of
// the regenerated lookup exactly as written there.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/quotes.dart';
import 'package:just_breathe/generated/l10n.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/screens/about_screen.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// Every plain message of the .arb files, by key
Map<String, String Function(S)> get getters => {
      'tagline': (s) => s.tagline,
      'durationSettingLabel': (s) => s.durationSettingLabel,
      'playSoundSettingLabel': (s) => s.playSoundSettingLabel,
      'zenModeSettingLabel': (s) => s.zenModeSettingLabel,
      'beginButton': (s) => s.beginButton,
      'endButton': (s) => s.endButton,
      'homeButton': (s) => s.homeButton,
      'aboutBlurb': (s) => s.aboutBlurb,
      'attributonButton': (s) => s.attributonButton,
      'contactButton': (s) => s.contactButton,
      'websiteButton': (s) => s.websiteButton,
      'aristotleQuote': (s) => s.aristotleQuote,
      'yogandaQuote': (s) => s.yogandaQuote,
      'millerQuote': (s) => s.millerQuote,
      'papiniQuote': (s) => s.papiniQuote,
      'oprahQuote': (s) => s.oprahQuote,
      'hanhQuote': (s) => s.hanhQuote,
      'guytonQuote': (s) => s.guytonQuote,
      'maguireQuote': (s) => s.maguireQuote,
      'parillaQuote': (s) => s.parillaQuote,
      'anonQuote': (s) => s.anonQuote,
      'proverbQuote': (s) => s.proverbQuote,
      'browningQuote': (s) => s.browningQuote,
      'matthiessenQuote': (s) => s.matthiessenQuote,
      'plathQuote': (s) => s.plathQuote,
    };

Map<String, dynamic> arb(String name) {
  return jsonDecode(File('lib/l10n/intl_$name.arb').readAsStringSync())
      as Map<String, dynamic>;
}

/// HEAD quotes.dart: author, and the message holding the quote, in order
const quoteOrder = [
  ('Aristotle', 'aristotleQuote'),
  ('Paramahansa Yogananda', 'yogandaQuote'),
  ('John Miller', 'millerQuote'),
  ('Giovanni Papini', 'papiniQuote'),
  ('Oprah Winfrey', 'oprahQuote'),
  ('Thich Nhat Hanh', 'hanhQuote'),
  ('Dr. Arthur C. Guyton', 'guytonQuote'),
  ('Gregory Maguire', 'maguireQuote'),
  ('Lana Parrilla', 'parillaQuote'),
  ('Unknown', 'anonQuote'),
  ('Proverb', 'proverbQuote'),
  ('Elizabeth Barrett Browning', 'browningQuote'),
  ('Peter Matthiessen', 'matthiessenQuote'),
  ('Sylvia Plath', 'plathQuote'),
];

const locales = {
  'en': Locale('en'),
  'fr_CA': Locale('fr', 'CA'),
  'fr_FR': Locale('fr', 'FR'),
};

Future<S> loadIn(WidgetTester tester, Locale locale) async {
  late S s;
  await pumpHost(
    tester,
    Builder(builder: (context) {
      s = S.of(context);
      return const SizedBox();
    }),
    locale: locale,
  );
  return s;
}

void main() {
  group('held-out translations', () {
    test('the test knows every message of the .arb files', () {
      for (final name in locales.keys) {
        final keys = arb(name).keys.where((key) => !key.startsWith('@')).toSet();
        expect(keys, {...getters.keys, 'presetDuration', 'sideLengthSettingLabel', 'sideLengthOption', 'breatheInLabel', 'holdLabel', 'breatheOutLabel'}, reason: name);
      }
    });

    test('supports exactly en, fr_CA and fr_FR, English first (the fallback)',
        () {
      expect(S.delegate.supportedLocales, const [
        Locale('en'),
        Locale('fr', 'CA'),
        Locale('fr', 'FR'),
      ]);
    });

    locales.forEach((name, locale) {
      testWidgets('$name: every message is served exactly as written in '
          'intl_$name.arb', (tester) async {
        final expected = arb(name);
        final s = await loadIn(tester, locale);

        getters.forEach((key, read) {
          expect(read(s), expected[key], reason: '$name / $key');
        });
      });

      testWidgets('$name: presetDuration fills in the minutes', (tester) async {
        final template = arb(name)['presetDuration'] as String;
        final s = await loadIn(tester, locale);

        for (final minutes in [5, 10, 15, 20, 30, 45, 60, 120]) {
          expect(
            s.presetDuration(minutes),
            template.replaceAll('{minute}', '$minutes'),
          );
        }
        expect(s.presetDuration(1), '1 minutes'); // no plural handling
      });

      testWidgets('$name: the quotes are the original fourteen, in order, '
          'each with its own author', (tester) async {
        final expected = arb(name);
        late List<(String, String)> quotes;
        await pumpHost(
          tester,
          Builder(builder: (context) {
            quotes = [
              for (final quote in kDefaultQuotes(context))
                (quote.author, quote.body),
            ];
            return const SizedBox();
          }),
          locale: locale,
        );

        expect(quotes, [
          for (final (author, key) in quoteOrder)
            (author, expected[key] as String),
        ]);
      });
    });

    testWidgets('getQuote draws from the whole list: over time it returns '
        'more than one quote, always one of the fourteen', (tester) async {
      late BuildContext context;
      await pumpHost(tester, Builder(builder: (c) {
        context = c;
        return const SizedBox();
      }));
      final all = kDefaultQuotes(context).map((quote) => quote.body).toSet();

      // The original seeds its generator with the current millisecond:
      // spread the draws over a few dozen milliseconds
      final drawn = <String>{};
      await tester.runAsync(() async {
        for (var i = 0; i < 60; i++) {
          drawn.add(getQuote(context).body);
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
      });

      expect(all.containsAll(drawn), isTrue);
      expect(drawn.length, greaterThan(3));
    });

    testWidgets('French main screen: translated labels, but mode names, '
        'descriptions and durations as the original left them',
        (tester) async {
      await pumpHost(tester, MainScreen(), locale: const Locale('fr', 'FR'));
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      expect(find.text('Durée'), findsOneWidget);
      expect(find.text('Jouer des sons'), findsOneWidget);
      expect(find.text('Mode zen'), findsOneWidget);
      expect(find.text('DÉBUTER'), findsOneWidget);
      // hard-coded in English in the original
      expect(find.text('Follow your intuition and breathe freely'),
          findsOneWidget);
      expect(find.text('Box'), findsOneWidget);
      expect(find.text('Wim Hof'), findsOneWidget);
      // "{minute} minutes" in both languages
      expect(find.text('5 minutes'), findsOneWidget);
    });

    testWidgets('French completion screen', (tester) async {
      late BuildContext context;
      await pumpHost(
        tester,
        Builder(builder: (c) {
          context = c;
          return const SizedBox();
        }),
        locale: const Locale('fr', 'CA'),
      );
      final quote = kDefaultQuotes(context)[3];
      await pumpHost(tester, CompletionScreen(quote: quote),
          locale: const Locale('fr', 'CA'));

      expect(find.text('RETOURNER'), findsOneWidget);
      expect(
        find.text('“Respirez est le plus grand bonheur de la vie.”'),
        findsOneWidget,
      );
      expect(find.text('Giovanni Papini'), findsOneWidget);
    });

    testWidgets('French about screen', (tester) async {
      await pumpHost(tester, const AboutScreen(),
          locale: const Locale('fr', 'FR'));

      expect(find.text('Site internet'), findsOneWidget);
      expect(find.text('Attributions'), findsOneWidget);
      expect(find.text('Contact'), findsOneWidget);
      expect(
        find.text('Une application de méditation minimale.\n'
            "Il n'y a pas de cours payants ni d'abonnement.\n"
            "C'est juste toi, l'esprit et le souffle."),
        findsOneWidget,
      );
      expect(find.text('justBreathe'), findsOneWidget);
    });
  });

  group('held-out locale resolution (real app)', () {
    Future<void> launchWith(WidgetTester tester, List<Locale> device) async {
      tester.platformDispatcher.localesTestValue = device;
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpApp(tester, state: AppState());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();
    }

    testWidgets('fr_FR device: French', (tester) async {
      await launchWith(tester, const [Locale('fr', 'FR')]);
      expect(find.text('Mode zen'), findsOneWidget);
      expect(Localizations.localeOf(tester.element(find.byType(MainScreen))),
          const Locale('fr', 'FR'));
    });

    testWidgets('a French the app has no flavour for (fr_BE, plain fr): '
        'still French', (tester) async {
      await launchWith(tester, const [Locale('fr', 'BE')]);
      expect(find.text('Mode zen'), findsOneWidget);
      expect(find.text('DÉBUTER'), findsOneWidget);
    });

    testWidgets('plain fr device: French', (tester) async {
      await launchWith(tester, const [Locale('fr')]);
      expect(find.text('Jouer des sons'), findsOneWidget);
    });

    testWidgets('en_GB device: English', (tester) async {
      await launchWith(tester, const [Locale('en', 'GB')]);
      expect(find.text('Zen Mode'), findsOneWidget);
      expect(find.text('BEGIN'), findsOneWidget);
    });

    testWidgets('an unsupported language (de): falls back to English',
        (tester) async {
      await launchWith(tester, const [Locale('de', 'DE')]);
      expect(find.text('Zen Mode'), findsOneWidget);
      expect(find.text('Play Sounds'), findsOneWidget);
      expect(find.text('BEGIN'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unsupported first choice, French second: French',
        (tester) async {
      await launchWith(tester, const [Locale('de', 'DE'), Locale('fr', 'CA')]);
      expect(find.text('Mode zen'), findsOneWidget);
    });
  });
}
