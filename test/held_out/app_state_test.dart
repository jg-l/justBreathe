// Held-out: app state (HEAD:lib/model/settings.dart, settings.g.dart and
// providers/settings_provider.dart).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';

List<Object> fields(AppState s) =>
    [s.isZenMode, s.playSounds, s.isDarkMode, s.duration];

void main() {
  group('held-out AppState.copyWith', () {
    // The original generated copyWith was `field ?? this.field` for each of
    // the four fields.
    final samples = [
      AppState(),
      AppState(isZenMode: true),
      AppState(playSounds: true),
      AppState(isDarkMode: true),
      AppState(duration: const Duration(minutes: 45)),
      AppState(
        isZenMode: true,
        playSounds: true,
        isDarkMode: true,
        duration: const Duration(seconds: 1),
      ),
    ];

    test('with no argument returns an equal-valued, distinct object', () {
      for (final state in samples) {
        final copy = state.copyWith();
        expect(copy, isNot(same(state)));
        expect(fields(copy), fields(state));
      }
    });

    test('changes exactly the one field given, for every field and sample',
        () {
      for (final state in samples) {
        expect(fields(state.copyWith(isZenMode: !state.isZenMode)),
            [!state.isZenMode, state.playSounds, state.isDarkMode, state.duration]);
        expect(fields(state.copyWith(playSounds: !state.playSounds)),
            [state.isZenMode, !state.playSounds, state.isDarkMode, state.duration]);
        expect(fields(state.copyWith(isDarkMode: !state.isDarkMode)),
            [state.isZenMode, state.playSounds, !state.isDarkMode, state.duration]);
        const other = Duration(minutes: 7);
        expect(fields(state.copyWith(duration: other)),
            [state.isZenMode, state.playSounds, state.isDarkMode, other]);
      }
    });

    test('can set a flag to false (false is not "absent")', () {
      final on = AppState(isZenMode: true, playSounds: true, isDarkMode: true);
      expect(on.copyWith(isZenMode: false).isZenMode, isFalse);
      expect(on.copyWith(playSounds: false).playSounds, isFalse);
      expect(on.copyWith(isDarkMode: false).isDarkMode, isFalse);
      expect(on.copyWith(duration: Duration.zero).duration, Duration.zero);
    });

    test('changes several fields at once and never touches the source', () {
      final state = AppState();
      final copy = state.copyWith(
        isZenMode: true,
        isDarkMode: true,
        duration: const Duration(minutes: 20),
      );
      expect(fields(copy), [true, false, true, const Duration(minutes: 20)]);
      expect(fields(state), [false, false, false, const Duration(minutes: 5)]);
    });
  });

  group('held-out AppStateNotifier', () {
    ProviderContainer containerWith([AppState? initial]) {
      final container = ProviderContainer(
        overrides: [
          if (initial != null)
            appStateProvider.overrideWith(() => AppStateNotifier(initial)),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('an initial state is taken whole', () {
      final container = containerWith(AppState(
        isZenMode: true,
        playSounds: true,
        isDarkMode: true,
        duration: const Duration(minutes: 120),
      ));
      expect(fields(container.read(appStateProvider)),
          [true, true, true, const Duration(minutes: 120)]);
    });

    test('each toggle flips its own flag only, from either position', () {
      for (final start in [
        AppState(),
        AppState(isZenMode: true, playSounds: true, isDarkMode: true),
      ]) {
        final on = start.isZenMode;
        final container = containerWith(start);
        final notifier = container.read(appStateProvider.notifier);
        List<Object> now() => fields(container.read(appStateProvider));

        notifier.toggleZenMode();
        expect(now(), [!on, on, on, const Duration(minutes: 5)]);
        notifier.togglePlaySounds();
        expect(now(), [!on, !on, on, const Duration(minutes: 5)]);
        notifier.toggleDarkMode();
        expect(now(), [!on, !on, !on, const Duration(minutes: 5)]);
        notifier.toggleZenMode();
        expect(now(), [on, !on, !on, const Duration(minutes: 5)]);
      }
    });

    test('setDuration takes any duration and leaves the flags alone', () {
      final container = containerWith(
          AppState(isZenMode: true, playSounds: true, isDarkMode: true));
      final notifier = container.read(appStateProvider.notifier);

      for (final duration in const [
        Duration(minutes: 120),
        Duration(seconds: 90),
        Duration.zero,
      ]) {
        notifier.setDuration(duration);
        expect(fields(container.read(appStateProvider)),
            [true, true, true, duration]);
      }
    });

    test('every change publishes a new state object and notifies, including '
        'setting the duration it already has', () {
      final container = containerWith();
      final notifier = container.read(appStateProvider.notifier);
      final seen = <AppState>[];
      container.listen(appStateProvider, (_, next) => seen.add(next));
      final initial = container.read(appStateProvider);

      notifier.toggleDarkMode();
      notifier.toggleDarkMode();
      notifier.setDuration(const Duration(minutes: 5)); // unchanged value
      notifier.togglePlaySounds();

      // StateNotifier notified on every assignment
      expect(seen, hasLength(4));
      expect(seen.toSet(), hasLength(4));
      expect(seen, isNot(contains(same(initial))));
      // states already handed out are never mutated afterwards
      expect(fields(initial), [false, false, false, const Duration(minutes: 5)]);
      expect(seen[0].isDarkMode, isTrue);
      expect(seen[1].isDarkMode, isFalse);
      expect(seen[3].playSounds, isTrue);
    });

    test('the state outlives its listeners (it is app-wide, never reset)', () {
      final container = containerWith();
      final subscription = container.listen(appStateProvider, (_, __) {});
      container.read(appStateProvider.notifier).toggleZenMode();
      subscription.close();

      expect(container.read(appStateProvider).isZenMode, isTrue);
    });

    test('separate apps (containers) do not share state', () {
      final a = containerWith();
      final b = containerWith();
      a.read(appStateProvider.notifier).toggleDarkMode();

      expect(a.read(appStateProvider).isDarkMode, isTrue);
      expect(b.read(appStateProvider).isDarkMode, isFalse);
    });
  });
}
