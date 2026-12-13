// Held-out: Duration.clockFmt, checked against an independent reference
// written from the original's doc comment and code
// (HEAD:lib/utils/extensions.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/utils/extensions.dart';

/// Reference: whole hours, minutes within the hour, seconds within the
/// minute, each padded to two digits; hours only shown from one hour up.
String reference(int totalSeconds) {
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  final s = totalSeconds % 60;
  String two(int n) => n < 10 ? '0$n' : '$n';
  return h >= 1 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

void main() {
  group('held-out clockFmt', () {
    test('agrees with the reference for every second of a two hour session',
        () {
      for (var s = 0; s <= 2 * 3600; s++) {
        expect(Duration(seconds: s).clockFmt(), reference(s), reason: '$s s');
      }
    });

    test('truncates sub-second parts at every position of the clock', () {
      for (final s in [0, 1, 59, 60, 61, 599, 600, 3599, 3600, 3601, 7199]) {
        for (final ms in [1, 499, 500, 999]) {
          expect(
            Duration(seconds: s, milliseconds: ms).clockFmt(),
            reference(s),
            reason: '$s s + $ms ms',
          );
        }
      }
    });

    test('switches format exactly at the one hour boundary', () {
      expect(const Duration(microseconds: 3600 * 1000000 - 1).clockFmt(),
          '59:59');
      expect(const Duration(hours: 1).clockFmt(), '01:00:00');
      expect(const Duration(hours: 1, microseconds: 1).clockFmt(), '01:00:00');
    });

    test('rolls minutes and seconds over at 60', () {
      expect(const Duration(seconds: 59).clockFmt(), '00:59');
      expect(const Duration(seconds: 60).clockFmt(), '01:00');
      expect(const Duration(seconds: 119).clockFmt(), '01:59');
      expect(const Duration(seconds: 120).clockFmt(), '02:00');
      expect(const Duration(minutes: 59, seconds: 60).clockFmt(), '01:00:00');
      expect(const Duration(seconds: 3661).clockFmt(), '01:01:01');
    });

    test('formats each preset the way the session first shows it', () {
      // The first tick shows the preset minus an instant
      const firstTick = {
        5: '04:59',
        10: '09:59',
        15: '14:59',
        20: '19:59',
        30: '29:59',
        45: '44:59',
        60: '59:59',
        120: '01:59:59',
      };
      firstTick.forEach((minutes, shown) {
        final remaining =
            Duration(minutes: minutes) - const Duration(milliseconds: 10);
        expect(remaining.clockFmt(), shown);
      });
    });

    test('does not cap or wrap the hours', () {
      expect(const Duration(hours: 10).clockFmt(), '10:00:00');
      expect(const Duration(hours: 99, minutes: 59, seconds: 59).clockFmt(),
          '99:59:59');
      expect(const Duration(hours: 100).clockFmt(), '100:00:00');
      expect(const Duration(days: 2, seconds: 5).clockFmt(), '48:00:05');
    });

    test('reads 00:00 for the whole last second and for any overshoot of '
        'less than a second', () {
      expect(const Duration(milliseconds: 999).clockFmt(), '00:00');
      expect(const Duration(microseconds: 1).clockFmt(), '00:00');
      expect(const Duration(microseconds: -1).clockFmt(), '00:00');
      expect(const Duration(milliseconds: -999).clockFmt(), '00:00');
    });

    test('characterisation: an overshoot of a second or more shows a minus '
        'sign (original quirk, the session never displays it for long)', () {
      // inSeconds.remainder(60) is negative, padLeft does not hide the sign
      expect(const Duration(seconds: -1).clockFmt(), '00:-1');
      expect(const Duration(seconds: -75).clockFmt(), '-1:-15');
    });
  });
}
