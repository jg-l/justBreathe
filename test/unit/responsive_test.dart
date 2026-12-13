import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/main.dart';

void main() {
  group('scaledDesignWidth', () {
    test('scales phones down from the 450 wide design', () {
      expect(scaledDesignWidth(320), 450);
      expect(scaledDesignWidth(390), 450);
      expect(scaledDesignWidth(449.9), 450);
    });

    test('lets the layout resize between 450 and 800', () {
      expect(scaledDesignWidth(450), isNull);
      expect(scaledDesignWidth(600), isNull);
      expect(scaledDesignWidth(799.9), isNull);
    });

    test('scales tablets up from the start of their range', () {
      expect(scaledDesignWidth(800), 800);
      expect(scaledDesignWidth(999), 800);
      expect(scaledDesignWidth(1000), 1000);
      expect(scaledDesignWidth(1199), 1000);
    });

    test('lets the layout resize from 1200 up', () {
      expect(scaledDesignWidth(1200), isNull);
      expect(scaledDesignWidth(2459), isNull);
    });

    test('scales very wide screens up from the 1200 wide column', () {
      expect(scaledDesignWidth(2460), 1200);
      expect(scaledDesignWidth(3840), 1200);
    });
  });

  group('shownWidth', () {
    test('is the whole screen up to 1200', () {
      expect(shownWidth(390), 390);
      expect(shownWidth(900), 900);
      expect(shownWidth(1200), 1200);
    });

    test('is a 1200 wide column on wider screens', () {
      expect(shownWidth(1201), 1200);
      expect(shownWidth(1920), 1200);
      expect(shownWidth(2459), 1200);
    });

    test('grows with the screen again from 2460 up', () {
      expect(shownWidth(2460), 1200);
      expect(shownWidth(2560), 1300);
      expect(shownWidth(3840), 2580);
    });
  });
}
