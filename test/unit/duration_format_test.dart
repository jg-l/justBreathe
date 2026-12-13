import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/utils/extensions.dart';

void main() {
  group('Duration.clockFmt', () {
    test('shows minutes and seconds below one hour', () {
      expect(const Duration(minutes: 5).clockFmt(), '05:00');
      expect(const Duration(minutes: 45).clockFmt(), '45:00');
      expect(const Duration(minutes: 12, seconds: 34).clockFmt(), '12:34');
      expect(const Duration(minutes: 59, seconds: 59).clockFmt(), '59:59');
    });

    test('pads single digits with a zero', () {
      expect(const Duration(seconds: 7).clockFmt(), '00:07');
      expect(const Duration(minutes: 3, seconds: 9).clockFmt(), '03:09');
    });

    test('adds the hours from one hour up', () {
      expect(const Duration(minutes: 60).clockFmt(), '01:00:00');
      expect(const Duration(minutes: 120).clockFmt(), '02:00:00');
      expect(
        const Duration(hours: 1, minutes: 1, seconds: 1).clockFmt(),
        '01:01:01',
      );
      expect(
        const Duration(hours: 1, minutes: 59, seconds: 59).clockFmt(),
        '01:59:59',
      );
    });

    test('drops the hours as soon as less than an hour is left', () {
      expect(
        const Duration(minutes: 59, seconds: 59, milliseconds: 990).clockFmt(),
        '59:59',
      );
    });

    test('rounds down to the whole second', () {
      expect(
        const Duration(minutes: 4, seconds: 59, milliseconds: 990).clockFmt(),
        '04:59',
      );
      expect(const Duration(milliseconds: 999).clockFmt(), '00:00');
    });

    test('reads zero when the time is up', () {
      expect(Duration.zero.clockFmt(), '00:00');
    });

    test('still reads zero on the tick that slightly overshoots the end', () {
      expect(const Duration(milliseconds: -10).clockFmt(), '00:00');
    });
  });
}
