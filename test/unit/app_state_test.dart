import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_breathe/model/settings.dart';
import 'package:just_breathe/providers/settings_provider.dart';

void main() {
  group('AppState', () {
    test('starts as a five minute session with everything off', () {
      final state = AppState();
      expect(state.duration, const Duration(minutes: 5));
      expect(state.isZenMode, isFalse);
      expect(state.playSounds, isFalse);
      expect(state.isDarkMode, isFalse);
    });

    test('copyWith changes only the given fields', () {
      final state = AppState(
        isZenMode: true,
        playSounds: true,
        isDarkMode: true,
        duration: const Duration(minutes: 20),
      );

      final copy = state.copyWith(duration: const Duration(minutes: 45));

      expect(copy, isNot(same(state)));
      expect(copy.duration, const Duration(minutes: 45));
      expect(copy.isZenMode, isTrue);
      expect(copy.playSounds, isTrue);
      expect(copy.isDarkMode, isTrue);
      expect(state.duration, const Duration(minutes: 20));
    });

    test('toggle flips a bool', () {
      expect(true.toggle(), isFalse);
      expect(false.toggle(), isTrue);
    });
  });

  group('AppStateNotifier', () {
    late ProviderContainer container;
    AppState state() => container.read(appStateProvider);
    AppStateNotifier notifier() => container.read(appStateProvider.notifier);

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    test('starts from the default state', () {
      expect(state().duration, const Duration(minutes: 5));
      expect(state().isZenMode, isFalse);
      expect(state().playSounds, isFalse);
      expect(state().isDarkMode, isFalse);
    });

    test('can start from a given state', () {
      final container = ProviderContainer(
        overrides: [
          appStateProvider.overrideWith(
            () => AppStateNotifier(AppState(isZenMode: true)),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appStateProvider).isZenMode, isTrue);
    });

    test('toggleZenMode turns zen mode on, then off again', () {
      notifier().toggleZenMode();
      expect(state().isZenMode, isTrue);
      notifier().toggleZenMode();
      expect(state().isZenMode, isFalse);
    });

    test('togglePlaySounds turns the sounds on, then off again', () {
      notifier().togglePlaySounds();
      expect(state().playSounds, isTrue);
      notifier().togglePlaySounds();
      expect(state().playSounds, isFalse);
    });

    test('toggleDarkMode turns dark mode on, then off again', () {
      notifier().toggleDarkMode();
      expect(state().isDarkMode, isTrue);
      notifier().toggleDarkMode();
      expect(state().isDarkMode, isFalse);
    });

    test('setDuration changes the session length', () {
      notifier().setDuration(const Duration(minutes: 30));
      expect(state().duration, const Duration(minutes: 30));
    });

    test('each setting changes on its own', () {
      notifier().toggleZenMode();
      notifier().setDuration(const Duration(minutes: 10));
      notifier().toggleDarkMode();

      expect(state().isZenMode, isTrue);
      expect(state().duration, const Duration(minutes: 10));
      expect(state().isDarkMode, isTrue);
      expect(state().playSounds, isFalse);
    });

    test('tells its listeners about every change', () {
      final seen = <AppState>[];
      container.listen(appStateProvider, (_, next) => seen.add(next));

      notifier().toggleZenMode();
      notifier().setDuration(const Duration(minutes: 15));

      expect(seen, hasLength(2));
      expect(seen.last.isZenMode, isTrue);
      expect(seen.last.duration, const Duration(minutes: 15));
    });
  });
}
