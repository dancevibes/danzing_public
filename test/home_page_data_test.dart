import 'package:dan_z_i_n_g/backend/schema/users_record.dart';
import 'package:dan_z_i_n_g/pages/home_page/home_page_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_preview_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Comp Mode user preference', () {
    test('reads saved preference and defaults missing preference to false', () {
      final reference = PreviewDocumentReference(id: 'user-id');
      final enabled = UsersRecord.getDocumentFromData({
        'isCompMode': true,
      }, reference);
      final legacy = UsersRecord.getDocumentFromData({}, reference);

      expect(enabled.isCompMode, isTrue);
      expect(legacy.isCompMode, isFalse);
    });

    test('writes the preference to the current user document', () async {
      final userRef = PreviewDocumentReference(
        id: 'user-id',
        data: {'userRole': 'dancer', 'display_name': 'Preview User'},
      );

      await saveCompModePreference(userRef: userRef, enabled: true);

      expect(userRef.data['isCompMode'], isTrue);
      expect(userRef.data['userRole'], 'dancer');
      expect(userRef.data['display_name'], 'Preview User');
      await saveCompModePreference(userRef: userRef, enabled: false);
      expect(userRef.data['isCompMode'], isFalse);
      expect(
        UsersRecord.getDocumentFromData(userRef.data, userRef).isCompMode,
        isFalse,
      );
    });

    test('loads only the supplied quotes from the bundled JSON asset', () async {
      final contents = await rootBundle.loadString(
        'assets/jsons/comp_quotes.json',
      );
      final quotes = parseCompQuotes(contents);

      expect(quotes.map((quote) => quote.quote), [
        'Practice like you’ve never won, perform like you’ve never lost.',
        'Don’t practice until you get it right, practice until you can’t get it wrong.',
        'Dance like no one’s watching.',
        'Preparedness is professionalism.',
        'We’ve already done all the preparation that we can.',
        'Hard work always does pay off.',
        'It is JUST three judges.',
        'The stage lights will blind you and the stage will be slippery.',
        'Just give it your all and you should be proud of yourself.',
        'Dance is not for the win.',
        'The best dancers put in the best effort.',
        'Your placement will not truly matter in the long run.',
        'Focus on what’s in your control.',
        'Stay in the zone and focus on yourself.',
        'Pro tip: Have a playlist just for when you’re backstage.',
        'Focus on yourself.',
        'Be a team player.',
        'One dancer’s success does not take away from your own.',
        'Work hard, train hard, play hard.',
        'Be proud that you put yourself out there on stage.',
        'Everything happens for a reason.',
        'Pro tip: prepare as much as you can beforehand',
        'Dancers can support other dancers.',
        'Truly, just focus on yourself.',
        'Dancers are capable and can have amazing work ethics.',
      ]);
      expect(quotes.map((quote) => quote.author), everyElement(isNull));

      final randomQuote = await loadRandomCompQuote(
        previousQuote: quotes.first.quote,
      );
      expect(randomQuote.quote, isNot(quotes.first.quote));
    });

    test('parses comp quote data with optional attribution', () {
      final quotes = parseCompQuotes(
        '[{"quote":"A comp quote","author":"A dancer"},'
        '{"quote":"An unattributed quote"}]',
      );

      expect(quotes, hasLength(2));
      expect(quotes.first.quote, 'A comp quote');
      expect(quotes.first.author, 'A dancer');
      expect(quotes.last.author, isNull);
    });

    test('rejects malformed or empty comp quote data', () {
      expect(
        () => parseCompQuotes('[{"author":"Missing quote"}]'),
        throwsFormatException,
      );
      expect(() => parseCompQuotes('[]'), throwsFormatException);
    });

    test('comp quote selection avoids the immediately previous quote', () {
      const current = PerformanceQuote(quote: 'Current');
      const next = PerformanceQuote(quote: 'Next');

      expect(
        chooseRandomCompQuote([
          current,
          next,
        ], previousQuote: current.quote).quote,
        next.quote,
      );
      expect(
        chooseRandomCompQuote([current], previousQuote: current.quote).quote,
        current.quote,
      );
    });

    test('standard dance quote selection retries the previous quote', () {
      final generatedQuotes = ['Current', 'Current', 'Next'].iterator;

      final quote = chooseDifferentDanceQuote(
        previousQuote: 'Current',
        generateQuote: () =>
            generatedQuotes.moveNext() ? generatedQuotes.current : null,
      );

      expect(quote, 'Next');
    });
  });
}
