import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/quotes.dart';
import 'package:just_breathe/generated/l10n.dart';
import 'package:just_breathe/model/quote.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/screens/meditation_screen.dart';
import 'package:just_breathe/utils/utils.dart';

import '../helpers/test_app.dart';

void main() {
  group('translations', () {
    test('exist in English and in two flavours of French', () {
      expect(
        S.delegate.supportedLocales,
        containsAll(const [
          Locale('en'),
          Locale('fr', 'CA'),
          Locale('fr', 'FR'),
        ]),
      );
    });

    testWidgets('put the main screen in French for a French locale',
        (tester) async {
      await pumpInApp(
        tester,
        MainScreen(),
        locale: const Locale('fr', 'CA'),
      );
      await tester.tap(find.text('Free'));
      await tester.pumpAndSettle();

      expect(find.text('Durée'), findsOneWidget);
      expect(find.text('Jouer des sons'), findsOneWidget);
      expect(find.text('Mode zen'), findsOneWidget);
      expect(find.text('DÉBUTER'), findsOneWidget);
      expect(find.text('BEGIN'), findsNothing);
    });

    testWidgets('put the session screen in French too', (tester) async {
      await pumpInApp(
        tester,
        const MeditationScreen(),
        locale: const Locale('fr', 'FR'),
      );

      expect(find.text('TERMINER'), findsOneWidget);
    });
  });

  group('quotes', () {
    for (final locale in const [
      Locale('en'),
      Locale('fr', 'CA'),
      Locale('fr', 'FR'),
    ]) {
      testWidgets('are all written and attributed in $locale', (tester) async {
        late List<Quote> quotes;
        await pumpInApp(
          tester,
          Builder(builder: (context) {
            quotes = kDefaultQuotes(context);
            return const SizedBox();
          }),
          locale: locale,
        );

        expect(quotes, hasLength(14));
        for (final quote in quotes) {
          expect(quote.body.trim(), isNotEmpty);
          expect(quote.author.trim(), isNotEmpty);
        }
        expect(quotes.map((quote) => quote.body).toSet(), hasLength(14));
      });
    }

    testWidgets('getQuote picks one of them', (tester) async {
      late BuildContext context;
      await pumpInApp(
        tester,
        Builder(builder: (c) {
          context = c;
          return const SizedBox();
        }),
      );

      final bodies = kDefaultQuotes(context).map((quote) => quote.body);
      for (var i = 0; i < 20; i++) {
        expect(bodies, contains(getQuote(context).body));
      }
    });
  });
}
