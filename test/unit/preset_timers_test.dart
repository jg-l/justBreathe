import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/constants/preset_timers.dart';
import 'package:just_breathe/model/settings.dart';

void main() {
  group('kPresetTimers', () {
    test('offers the eight session lengths', () {
      expect(
        kPresetTimers.map((preset) => preset.inMinutes),
        [5, 10, 15, 20, 30, 45, 60, 120],
      );
    });

    test('lists every length once, shortest first', () {
      final sorted = [...kPresetTimers]..sort();
      expect(kPresetTimers, sorted);
      expect(kPresetTimers.toSet(), hasLength(kPresetTimers.length));
    });

    test('are all whole minutes', () {
      for (final preset in kPresetTimers) {
        expect(preset, Duration(minutes: preset.inMinutes));
      }
    });

    test('include the default session length', () {
      // The duration dropdown can only show a value that is one of its items
      expect(kPresetTimers, contains(AppState().duration));
    });
  });
}
