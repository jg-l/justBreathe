import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_breathe/model/settings.dart';

class AppStateNotifier extends Notifier<AppState> {
  AppStateNotifier([this._initialState]);

  final AppState? _initialState;

  @override
  AppState build() => _initialState ?? AppState();

  void toggleZenMode() {
    state = state.copyWith(isZenMode: !state.isZenMode);
  }

  void togglePlaySounds() {
    state = state.copyWith(playSounds: !state.playSounds);
  }

  void toggleDarkMode() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
  }

  void setDuration(Duration duration) {
    state = state.copyWith(duration: duration);
  }

  void setSideLength(Duration sideLength) {
    state = state.copyWith(sideLength: sideLength);
  }
}

final appStateProvider = NotifierProvider<AppStateNotifier, AppState>(
  AppStateNotifier.new,
);
